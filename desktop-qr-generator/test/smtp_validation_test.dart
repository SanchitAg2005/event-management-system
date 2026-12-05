import 'package:flutter_test/flutter_test.dart';
import 'package:qr_management_software/features/delivery/infrastructure/smtp_mailer.dart';

void main() {
  group('SMTP Pre-flight Email Validation & Sanitization Tests', () {
    final mailer = SmtpMailer();

    test('Validates and normalizes valid email formats', () {
      expect(mailer.validateAndSanitizeEmail('  organizer@Technika.in  '), equals('organizer@technika.in'));
      expect(mailer.validateAndSanitizeEmail('organizer@example.com'), equals('organizer@example.com'));
      expect(mailer.validateAndSanitizeEmail('user.name+tag@sub.domain.co.in'), equals('user.name+tag@sub.domain.co.in'));
    });

    test('Rejects invalid, empty, or malformed email addresses', () {
      expect(mailer.validateAndSanitizeEmail(''), isNull);
      expect(mailer.validateAndSanitizeEmail('   '), isNull);
      expect(mailer.validateAndSanitizeEmail('invalid-email-no-at.com'), isNull);
      expect(mailer.validateAndSanitizeEmail('user@nodomain'), isNull);
      expect(mailer.validateAndSanitizeEmail('@domain.com'), isNull);
      expect(mailer.validateAndSanitizeEmail('user@.com'), isNull);
    });
  });
}
