import 'dart:async';
import 'dart:io';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:path/path.dart' as p;
import 'package:qr_management_software/core/config/config_manager.dart';
import 'package:qr_management_software/core/logging/app_logger.dart';
import 'package:qr_management_software/features/participants/domain/entities/participant.dart';
import 'package:qr_management_software/features/delivery/domain/entities/email_history_record.dart';
import 'package:qr_management_software/features/delivery/infrastructure/daily_rolling_smtp_logger.dart';

class SmtpDeliveryResult {
  final bool success;
  final EmailDeliveryStatus status;
  final String? failureReason;
  final String? smtpResponse;
  final int durationMs;

  const SmtpDeliveryResult({
    required this.success,
    required this.status,
    this.failureReason,
    this.smtpResponse,
    this.durationMs = 0,
  });
}

class SmtpMailer {
  final ConfigManager _configManager;
  final DailyRollingSmtpLogger _logger = DailyRollingSmtpLogger();

  SmtpMailer({ConfigManager? configManager})
      : _configManager = configManager ?? ConfigManager();

  /// Pre-flight validation and address sanitization
  String? validateAndSanitizeEmail(String rawEmail) {
    final sanitized = rawEmail.trim().toLowerCase();
    if (sanitized.isEmpty) return null;

    // Pragmatic syntax check: contains exactly one @, valid local-part, and valid domain-parts
    final parts = sanitized.split('@');
    if (parts.length != 2) return null;
    if (parts[0].isEmpty || parts[1].isEmpty) return null;

    final domainParts = parts[1].split('.');
    if (domainParts.length < 2 || domainParts.any((d) => d.isEmpty)) {
      return null;
    }

    return sanitized;
  }

  Future<SmtpDeliveryResult> sendQrEmail(Participant participant, {File? qrFile}) async {
    final stopwatch = Stopwatch()..start();
    final smtpConfig = _configManager.smtpConfig;
    final branding = _configManager.brandingConfig;

    // 1. Pre-flight Email Validation
    final sanitizedEmail = validateAndSanitizeEmail(participant.email);
    if (sanitizedEmail == null) {
      stopwatch.stop();
      final reason = participant.email.trim().isEmpty ? 'Empty/Missing Email' : 'Invalid Email Format (${participant.email})';
      await _logger.logAttempt(
        registrationId: participant.registrationId,
        participantName: participant.name,
        recipientEmail: participant.email,
        smtpHost: smtpConfig.host,
        smtpPort: smtpConfig.port,
        status: 'FAILED',
        durationMs: stopwatch.elapsedMilliseconds,
        failureReason: reason,
      );
      return SmtpDeliveryResult(
        success: false,
        status: EmailDeliveryStatus.failed,
        failureReason: reason,
        durationMs: stopwatch.elapsedMilliseconds,
      );
    }

    if (smtpConfig.username.isEmpty || smtpConfig.password.isEmpty) {
      stopwatch.stop();
      const reason = 'Authentication Error: SMTP username/password not configured in Settings';
      await _logger.logAttempt(
        registrationId: participant.registrationId,
        participantName: participant.name,
        recipientEmail: sanitizedEmail,
        smtpHost: smtpConfig.host,
        smtpPort: smtpConfig.port,
        status: 'FAILED',
        durationMs: stopwatch.elapsedMilliseconds,
        failureReason: reason,
      );
      return SmtpDeliveryResult(
        success: false,
        status: EmailDeliveryStatus.failed,
        failureReason: reason,
        durationMs: stopwatch.elapsedMilliseconds,
      );
    }

    // 2. Locate QR File on Disk
    final fileToSend = qrFile ?? File(p.join(_configManager.appConfig.outputDirectory, '${participant.registrationId}.png'));
    if (!fileToSend.existsSync()) {
      stopwatch.stop();
      final reason = 'QR Image File Not Found (${fileToSend.path})';
      await _logger.logAttempt(
        registrationId: participant.registrationId,
        participantName: participant.name,
        recipientEmail: sanitizedEmail,
        smtpHost: smtpConfig.host,
        smtpPort: smtpConfig.port,
        status: 'FAILED',
        durationMs: stopwatch.elapsedMilliseconds,
        failureReason: reason,
      );
      return SmtpDeliveryResult(
        success: false,
        status: EmailDeliveryStatus.failed,
        failureReason: reason,
        durationMs: stopwatch.elapsedMilliseconds,
      );
    }

    final smtpServer = SmtpServer(
      smtpConfig.host,
      port: smtpConfig.port,
      ssl: smtpConfig.port == 465,
      username: smtpConfig.username,
      password: smtpConfig.password,
      allowInsecure: true,
      ignoreBadCertificate: true,
    );

    // Format Semester and Course/Dept cleanly
    final rawSem = participant.semester.trim();
    String formattedSem = '';
    if (rawSem.isNotEmpty) {
      final lower = rawSem.toLowerCase();
      if (lower.startsWith('sem') || lower.startsWith('year')) {
        formattedSem = rawSem;
      } else {
        formattedSem = 'Sem $rawSem';
      }
    }

    final rawCourse = participant.course.trim();
    String deptSem = '';
    if (rawCourse.isNotEmpty && formattedSem.isNotEmpty) {
      deptSem = '$rawCourse ($formattedSem)';
    } else if (rawCourse.isNotEmpty) {
      deptSem = rawCourse;
    } else if (formattedSem.isNotEmpty) {
      deptSem = formattedSem;
    } else {
      deptSem = 'N/A';
    }

    // 3. Construct Plain-Text Fallback (Critical for Spam Filters / Gmail Deliverability)
    final plainTextBody = '''
Dear ${participant.name},

Attached is your official QR entry pass for ${branding.eventName} (Registration ID: ${participant.registrationId}).

Participant Details:
- Registration ID: ${participant.registrationId}
- Name: ${participant.name}
- Institution: ${participant.institution.isNotEmpty ? participant.institution : 'N/A'}
- Department / Semester: $deptSem

Please present this QR pass at the registration and verification counter.

Best regards,
${branding.eventName} Organizing Committee
''';

    // 4. Construct HTML Body
    String htmlBody = _configManager.emailTemplateHtml;
    if (htmlBody.isEmpty) {
      htmlBody = '<p>Hello {{name}}, here is your QR pass for {{event_name}} ({{registrationId}}).</p>';
    }

    htmlBody = htmlBody
        .replaceAll('{{name}}', participant.name)
        .replaceAll('{{registrationId}}', participant.registrationId)
        .replaceAll('{{event_name}}', branding.eventName)
        .replaceAll('{{institution}}', participant.institution.isNotEmpty ? participant.institution : 'N/A')
        .replaceAll('{{course}}', rawCourse.isNotEmpty ? rawCourse : 'N/A')
        .replaceAll('{{semester}}', formattedSem.isNotEmpty ? formattedSem : 'N/A')
        .replaceAll('{{dept_sem}}', deptSem);

    final fromAddr = smtpConfig.fromEmail.isNotEmpty ? smtpConfig.fromEmail : smtpConfig.username;
    final message = Message()
      ..from = Address(fromAddr, smtpConfig.fromName)
      ..recipients.add(Address(sanitizedEmail, participant.name))
      ..subject = '${branding.eventName} Entry Pass - ${participant.name} (${participant.registrationId})'
      ..text = plainTextBody
      ..html = htmlBody
      ..attachments.add(
        FileAttachment(fileToSend)
          ..fileName = '${participant.registrationId}_pass.png'
          ..contentType = 'image/png'
          ..location = Location.inline
          ..cid = '<qr_pass@technika>',
      );

    // Locate and attach Top-Left Header Logo (Always loading logo-ghdCRZ9d.png)
    // Try Flutter assets path first (where build places assets), then direct path
    File? logoFile = File(p.join(Directory.current.path, 'data', 'flutter_assets', 'assets', 'brand', 'logo-ghdCRZ9d.png'));
    if (!logoFile.existsSync()) {
      logoFile = File(p.join(Directory.current.path, 'assets', 'brand', 'logo-ghdCRZ9d.png'));
    }
    if (!logoFile.existsSync()) {
      final customLogoPath = branding.centerLogoPath.trim();
      if (customLogoPath.isNotEmpty) {
        final customFile = File(customLogoPath.startsWith('/') || customLogoPath.contains(':')
            ? customLogoPath
            : p.join(Directory.current.path, customLogoPath));
        if (customFile.existsSync()) {
          logoFile = customFile;
        }
      }
    }

    if (logoFile.existsSync()) {
      message.attachments.add(
        FileAttachment(logoFile)
          ..fileName = 'event_logo.png'
          ..contentType = 'image/png'
          ..location = Location.inline
          ..cid = '<event_logo@technika>',
      );
    }

    try {
      AppLogger.info('Dispatching QR email to $sanitizedEmail via ${smtpConfig.host}:${smtpConfig.port}...');
      final sendReport = await send(message, smtpServer).timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw TimeoutException('SMTP connection timed out after 30 seconds'),
      );

      stopwatch.stop();
      final duration = stopwatch.elapsedMilliseconds;

      final smtpResponse = 'SMTP Handover Completed: ${sendReport.toString()}';
      await _logger.logAttempt(
        registrationId: participant.registrationId,
        participantName: participant.name,
        recipientEmail: sanitizedEmail,
        smtpHost: smtpConfig.host,
        smtpPort: smtpConfig.port,
        status: 'SENT',
        durationMs: duration,
        smtpResponse: smtpResponse,
      );

      return SmtpDeliveryResult(
        success: true,
        status: EmailDeliveryStatus.sent,
        smtpResponse: smtpResponse,
        durationMs: duration,
      );
    } on SmtpMessageValidationException catch (e) {
      stopwatch.stop();
      final reason = 'Invalid Recipient or Message Header: ${e.message}';
      await _logger.logAttempt(
        registrationId: participant.registrationId,
        participantName: participant.name,
        recipientEmail: sanitizedEmail,
        smtpHost: smtpConfig.host,
        smtpPort: smtpConfig.port,
        status: 'FAILED',
        durationMs: stopwatch.elapsedMilliseconds,
        failureReason: reason,
      );
      return SmtpDeliveryResult(
        success: false,
        status: EmailDeliveryStatus.failed,
        failureReason: reason,
        durationMs: stopwatch.elapsedMilliseconds,
      );
    } on SmtpClientCommunicationException catch (e) {
      stopwatch.stop();
      final reason = 'Connection Lost / Communication Failure: ${e.message}';
      await _logger.logAttempt(
        registrationId: participant.registrationId,
        participantName: participant.name,
        recipientEmail: sanitizedEmail,
        smtpHost: smtpConfig.host,
        smtpPort: smtpConfig.port,
        status: 'FAILED',
        durationMs: stopwatch.elapsedMilliseconds,
        failureReason: reason,
      );
      return SmtpDeliveryResult(
        success: false,
        status: EmailDeliveryStatus.failed,
        failureReason: reason,
        durationMs: stopwatch.elapsedMilliseconds,
      );
    } on TimeoutException catch (e) {
      stopwatch.stop();
      final reason = 'Connection Timeout: ${e.message}';
      await _logger.logAttempt(
        registrationId: participant.registrationId,
        participantName: participant.name,
        recipientEmail: sanitizedEmail,
        smtpHost: smtpConfig.host,
        smtpPort: smtpConfig.port,
        status: 'FAILED',
        durationMs: stopwatch.elapsedMilliseconds,
        failureReason: reason,
      );
      return SmtpDeliveryResult(
        success: false,
        status: EmailDeliveryStatus.failed,
        failureReason: reason,
        durationMs: stopwatch.elapsedMilliseconds,
      );
    } catch (e, stack) {
      stopwatch.stop();
      String reason = 'SMTP Error: $e';
      if (e.toString().contains('535') || e.toString().contains('Authentication')) {
        reason = 'Authentication Failed: Invalid SMTP username or app password';
      } else if (e.toString().contains('550') || e.toString().contains('User unknown')) {
        reason = 'Recipient Rejected: Mailbox does not exist or rejected by recipient server';
      } else if (e.toString().contains('552')) {
        reason = 'Mailbox Full: Recipient storage exceeded';
      }

      AppLogger.error('SMTP Transmission Failed for $sanitizedEmail', e, stack);
      await _logger.logAttempt(
        registrationId: participant.registrationId,
        participantName: participant.name,
        recipientEmail: sanitizedEmail,
        smtpHost: smtpConfig.host,
        smtpPort: smtpConfig.port,
        status: 'FAILED',
        durationMs: stopwatch.elapsedMilliseconds,
        failureReason: reason,
      );
      return SmtpDeliveryResult(
        success: false,
        status: EmailDeliveryStatus.failed,
        failureReason: reason,
        durationMs: stopwatch.elapsedMilliseconds,
      );
    }
  }
}
