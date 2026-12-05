import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'config_models.dart';
import '../logging/app_logger.dart';

class ConfigManager {
  static final ConfigManager _instance = ConfigManager._internal();
  factory ConfigManager() => _instance;
  ConfigManager._internal();

  AppConfig appConfig = AppConfig.defaultConfig();
  BrandingConfig brandingConfig = BrandingConfig.defaultConfig();
  EncryptionConfig encryptionConfig = EncryptionConfig.defaultConfig();
  SmtpConfig smtpConfig = SmtpConfig.defaultConfig();
  SecurityConfig securityConfig = SecurityConfig.defaultConfig();
  String emailTemplateHtml = '';

  String get _configDir => p.join(Directory.current.path, 'config');

  Future<void> initialize() async {
    final dir = Directory(_configDir);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }

    appConfig = await _loadConfig('app_config.json', AppConfig.defaultConfig(), (j) => AppConfig.fromJson(j));
    brandingConfig = await _loadConfig('branding_config.json', BrandingConfig.defaultConfig(), (j) => BrandingConfig.fromJson(j));
    encryptionConfig = await _loadConfig('encryption.json', EncryptionConfig.defaultConfig(), (j) => EncryptionConfig.fromJson(j));
    smtpConfig = await _loadConfig('smtp.json', SmtpConfig.defaultConfig(), (j) => SmtpConfig.fromJson(j));
    securityConfig = await _loadConfig('security.json', SecurityConfig.defaultConfig(), (j) => SecurityConfig.fromJson(j));

    await _loadEmailTemplate();
  }

  Future<T> _loadConfig<T>(String filename, T fallback, T Function(Map<String, dynamic>) fromJson) async {
    final file = File(p.join(_configDir, filename));
    if (!file.existsSync()) {
      AppLogger.info('Config $filename not found, writing default.');
      await _writeConfig(filename, fallback);
      return fallback;
    }

    try {
      final content = await file.readAsString();
      final json = jsonDecode(content) as Map<String, dynamic>;
      return fromJson(json);
    } catch (e) {
      AppLogger.error('Failed to parse $filename, falling back to default', e);
      return fallback;
    }
  }

  Future<void> _writeConfig<T>(String filename, T config) async {
    final file = File(p.join(_configDir, filename));
    final jsonStr = const JsonEncoder.withIndent('  ').convert(config);
    await file.writeAsString(jsonStr);
  }

  Future<void> _loadEmailTemplate() async {
    final templateFile = File(p.join(_configDir, 'email_template.html'));
    if (templateFile.existsSync()) {
      emailTemplateHtml = await templateFile.readAsString();
    } else {
      final assetFile = File(p.join(Directory.current.path, 'assets', 'templates', 'email_template.html'));
      if (assetFile.existsSync()) {
        emailTemplateHtml = await assetFile.readAsString();
      } else {
        emailTemplateHtml = '''<!-- Email HTML Template for QR Delivery — Neo-Brutalism Table Layout -->
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>{{event_name}} Entry Pass</title>
  <style>
    body, table, td, p, a, li, blockquote {
      -webkit-text-size-adjust: 100%;
      -ms-text-size-adjust: 100%;
    }
    body {
      font-family: 'Segoe UI', 'Arial Black', Arial, sans-serif;
      background-color: #f0ece2;
      color: #1a1a1a;
      margin: 0;
      padding: 24px 12px;
    }
    .card {
      width: 100%;
      max-width: 560px;
      margin: 0 auto;
      background-color: #ffffff;
      border: 3px solid #1a1a1a;
      box-shadow: 8px 8px 0px #1a1a1a;
      border-collapse: collapse;
    }
    .header-td {
      background-color: #1a7a7a;
      border-bottom: 3px solid #1a1a1a;
      padding: 28px 24px 22px 24px;
      text-align: center;
    }
    .header-h1 {
      color: #ffffff;
      margin: 0;
      font-size: 26px;
      font-weight: 900;
      letter-spacing: 2px;
      text-transform: uppercase;
      line-height: 1.2;
    }
    .header-sub {
      color: #b8e6e6;
      font-size: 12px;
      margin: 8px 0 0 0;
      font-weight: 700;
      letter-spacing: 1px;
      text-transform: uppercase;
    }
    .badge-container {
      text-align: center;
      padding: 22px 24px 0 24px;
    }
    .badge-box {
      display: inline-block;
      background-color: #E8A838;
      color: #1a1a1a;
      padding: 8px 20px;
      border: 2.5px solid #1a1a1a;
      box-shadow: 4px 4px 0px #1a1a1a;
      font-weight: 800;
      font-size: 15px;
      letter-spacing: 1px;
      text-transform: uppercase;
    }
    .body-td {
      padding: 20px 24px 10px 24px;
      font-size: 15px;
      line-height: 1.6;
      color: #1a1a1a;
    }
    .details-table {
      width: 100%;
      border-collapse: collapse;
      border: 2.5px solid #1a1a1a;
      background-color: #f7f5ef;
      margin: 10px 0 16px 0;
    }
    .details-label {
      padding: 10px 14px;
      border-bottom: 2px solid #1a1a1a;
      font-size: 11px;
      font-weight: 700;
      text-transform: uppercase;
      color: #555555;
      letter-spacing: 0.5px;
      text-align: left;
    }
    .details-value {
      padding: 10px 14px;
      border-bottom: 2px solid #1a1a1a;
      font-size: 13px;
      font-weight: 700;
      color: #1a1a1a;
      text-align: right;
    }
    .last-row .details-label,
    .last-row .details-value {
      border-bottom: none;
    }
    .qr-td {
      text-align: center;
      padding: 20px 24px 28px 24px;
    }
    .qr-title {
      color: #1a7a7a;
      font-size: 13px;
      font-weight: 800;
      margin: 0 0 14px 0;
      text-transform: uppercase;
      letter-spacing: 1px;
    }
    .qr-frame {
      display: inline-block;
      background-color: #ffffff;
      padding: 14px;
      border: 3px solid #1a1a1a;
      box-shadow: 6px 6px 0px #E8A838;
    }
    .footer-td {
      background-color: #1a7a7a;
      border-top: 3px solid #1a1a1a;
      text-align: center;
      color: #d4f0f0;
      font-size: 11px;
      padding: 18px 24px;
      line-height: 1.7;
    }
  </style>
</head>
<body>
  <table role="presentation" class="card" align="center" cellpadding="0" cellspacing="0">
    <tr>
      <td class="header-td" style="background-color: #1a7a7a; border-bottom: 3px solid #1a1a1a; padding: 18px 24px;" align="left">
        <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">
          <tr>
            <td align="left" valign="middle">
              <div style="background-color: #ffffff; display: inline-block; padding: 6px 10px; border: 2.5px solid #1a1a1a; box-shadow: 3px 3px 0px #1a1a1a;">
                <img src="cid:event_logo@technika" alt="Example University" height="34" style="display: block; height: 34px; width: auto; max-width: 170px; border: 0;" />
              </div>
            </td>
            <td align="right" valign="middle" style="padding-left: 12px;">
              <h1 class="header-h1" style="color: #ffffff; margin: 0; font-size: 22px; font-weight: 900; letter-spacing: 1.5px; text-transform: uppercase; line-height: 1.2;">{{event_name}}</h1>
              <p class="header-sub" style="color: #b8e6e6; font-size: 11px; margin: 4px 0 0 0; font-weight: 700; letter-spacing: 0.8px; text-transform: uppercase;">Official Participant Pass</p>
            </td>
          </tr>
        </table>
      </td>
    </tr>
    <tr>
      <td class="badge-container" align="center">
        <div class="badge-box">{{registrationId}}</div>
      </td>
    </tr>
    <tr>
      <td class="body-td" align="left">
        <p style="margin: 0 0 12px 0;">Dear <strong>{{name}}</strong>,</p>
        <p style="margin: 0;">Your official entry QR pass for <strong>{{event_name}}</strong> is ready. Please present this QR code at the check-in desk upon arrival.</p>
      </td>
    </tr>
    <tr>
      <td style="padding: 0 24px;" align="center">
        <table role="presentation" class="details-table" cellpadding="0" cellspacing="0">
          <tr>
            <td class="details-label" align="left" width="40%">Participant</td>
            <td class="details-value" align="right" width="60%">{{name}}</td>
          </tr>
          <tr>
            <td class="details-label" align="left" width="40%">Registration ID</td>
            <td class="details-value" align="right" width="60%">{{registrationId}}</td>
          </tr>
          <tr>
            <td class="details-label" align="left" width="40%">Institution</td>
            <td class="details-value" align="right" width="60%">{{institution}}</td>
          </tr>
          <tr class="last-row">
            <td class="details-label" align="left" width="40%">Dept / Semester</td>
            <td class="details-value" align="right" width="60%">{{dept_sem}}</td>
          </tr>
        </table>
      </td>
    </tr>
    <tr>
      <td class="qr-td" align="center">
        <p class="qr-title">↓ Scan at Event Venue Desk ↓</p>
        <div class="qr-frame">
          <img src="cid:qr_pass@technika" alt="QR Entry Pass" width="220" height="220" style="display: block; width: 220px; height: 220px; border: 0;" />
        </div>
      </td>
    </tr>
    <tr>
      <td class="footer-td" align="center">
        Automated dispatch from the <strong>{{event_name}}</strong> Operations Committee.<br/>
        Please keep this pass confidential — do not share your QR code.
      </td>
    </tr>
  </table>
</body>
</html>
''';
      }
      await templateFile.writeAsString(emailTemplateHtml);
    }
  }

  Future<void> saveAppConfig(AppConfig config) async {
    appConfig = config;
    await _writeConfig('app_config.json', config);
  }

  Future<void> saveBrandingConfig(BrandingConfig config) async {
    brandingConfig = config;
    await _writeConfig('branding_config.json', config);
  }

  Future<void> saveSmtpConfig(SmtpConfig config) async {
    smtpConfig = config;
    await _writeConfig('smtp.json', config);
  }

  Future<void> saveSecurityConfig(SecurityConfig config) async {
    securityConfig = config;
    await _writeConfig('security.json', config);
  }
}
