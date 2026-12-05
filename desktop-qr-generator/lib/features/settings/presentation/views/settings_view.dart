import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:qr_management_software/core/config/config_manager.dart';
import 'package:qr_management_software/core/config/config_models.dart';
import 'package:qr_management_software/core/theme/app_theme.dart';
import 'package:qr_management_software/features/qr_generator/infrastructure/qr_render_engine.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final _configManager = ConfigManager();

  // App Config Controllers
  late TextEditingController _mongoUriCtrl;
  late TextEditingController _dbNameCtrl;
  late TextEditingController _outDirCtrl;

  // Branding Controllers & State
  late TextEditingController _eventNameCtrl;
  late TextEditingController _primaryColorCtrl;
  late TextEditingController _secondaryColorCtrl;
  late TextEditingController _qrFgColorCtrl;
  late TextEditingController _qrBgColorCtrl;
  late TextEditingController _centerLogoPathCtrl;
  late String _moduleShape;
  late String _finderStyle;
  late double _logoScale;
  late bool _transparentBg;

  // SMTP Controllers
  late TextEditingController _smtpHostCtrl;
  late TextEditingController _smtpPortCtrl;
  late TextEditingController _smtpUserCtrl;
  late TextEditingController _smtpPassCtrl;
  late TextEditingController _smtpFromNameCtrl;
  late TextEditingController _smtpFromEmailCtrl;

  // Security Controller
  late TextEditingController _newPinCtrl;

  // Live QR Preview
  Uint8List? _liveQrPreviewBytes;
  bool _isGeneratingPreview = false;

  @override
  void initState() {
    super.initState();
    final app = _configManager.appConfig;
    final brand = _configManager.brandingConfig;
    final smtp = _configManager.smtpConfig;

    _mongoUriCtrl = TextEditingController(text: app.mongoUri);
    _dbNameCtrl = TextEditingController(text: app.databaseName);
    _outDirCtrl = TextEditingController(text: app.outputDirectory);

    _eventNameCtrl = TextEditingController(text: brand.eventName);
    _primaryColorCtrl = TextEditingController(text: brand.primaryColorHex);
    _secondaryColorCtrl = TextEditingController(text: brand.secondaryColorHex);
    _qrFgColorCtrl = TextEditingController(text: brand.qrForegroundColorHex);
    _qrBgColorCtrl = TextEditingController(text: brand.qrBackgroundColorHex);
    _centerLogoPathCtrl = TextEditingController(text: brand.centerLogoPath);
    _moduleShape = brand.qrModuleShape;
    _finderStyle = brand.finderPatternStyle;
    _logoScale = brand.centerLogoScale;
    _transparentBg = brand.transparentBackground;

    _smtpHostCtrl = TextEditingController(text: smtp.host);
    _smtpPortCtrl = TextEditingController(text: smtp.port.toString());
    _smtpUserCtrl = TextEditingController(text: smtp.username);
    _smtpPassCtrl = TextEditingController(text: smtp.password);
    _smtpFromNameCtrl = TextEditingController(text: smtp.fromName);
    _smtpFromEmailCtrl = TextEditingController(text: smtp.fromEmail);

    _newPinCtrl = TextEditingController();

    _updateLivePreview();
  }

  Future<void> _updateLivePreview() async {
    if (_isGeneratingPreview) return;
    setState(() => _isGeneratingPreview = true);

    try {
      final engine = QrRenderEngine();
      final tempBrand = BrandingConfig(
        eventName: _eventNameCtrl.text,
        primaryColorHex: _primaryColorCtrl.text,
        secondaryColorHex: _secondaryColorCtrl.text,
        qrForegroundColorHex: _qrFgColorCtrl.text,
        qrBackgroundColorHex: _qrBgColorCtrl.text,
        transparentBackground: _transparentBg,
        qrModuleShape: _moduleShape,
        finderPatternStyle: _finderStyle,
        centerLogoPath: _centerLogoPathCtrl.text.trim(),
        centerLogoScale: _logoScale,
        errorCorrectionLevel: 'H',
        qrResolution: 512,
      );

      final bytes = await engine.generateQrImageBytes(
        registrationId: 'TECH26-00001',
        participantName: 'Sample Participant',
        customBranding: tempBrand,
      );

      if (mounted) {
        setState(() {
          _liveQrPreviewBytes = bytes;
          _isGeneratingPreview = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isGeneratingPreview = false);
    }
  }

  Future<void> _saveAllSettings() async {
    // 1. Save App Config
    final updatedApp = _configManager.appConfig.copyWith(
      mongoUri: _mongoUriCtrl.text.trim(),
      databaseName: _dbNameCtrl.text.trim(),
      outputDirectory: _outDirCtrl.text.trim(),
    );
    await _configManager.saveAppConfig(updatedApp);

    // 2. Save Branding Config
    final updatedBrand = _configManager.brandingConfig.copyWith(
      eventName: _eventNameCtrl.text.trim(),
      primaryColorHex: _primaryColorCtrl.text.trim(),
      secondaryColorHex: _secondaryColorCtrl.text.trim(),
      qrForegroundColorHex: _qrFgColorCtrl.text.trim(),
      qrBackgroundColorHex: _qrBgColorCtrl.text.trim(),
      centerLogoPath: _centerLogoPathCtrl.text.trim(),
      transparentBackground: _transparentBg,
      qrModuleShape: _moduleShape,
      finderPatternStyle: _finderStyle,
      centerLogoScale: _logoScale,
    );
    await _configManager.saveBrandingConfig(updatedBrand);

    // 3. Save SMTP Config
    final updatedSmtp = SmtpConfig(
      host: _smtpHostCtrl.text.trim(),
      port: int.tryParse(_smtpPortCtrl.text.trim()) ?? 587,
      username: _smtpUserCtrl.text.trim(),
      password: _smtpPassCtrl.text.trim(),
      fromName: _smtpFromNameCtrl.text.trim(),
      fromEmail: _smtpFromEmailCtrl.text.trim(),
    );
    await _configManager.saveSmtpConfig(updatedSmtp);

    // 4. Update PIN if entered
    if (_newPinCtrl.text.trim().isNotEmpty) {
      final newHash = sha256.convert(utf8.encode(_newPinCtrl.text.trim())).toString();
      await _configManager.saveSecurityConfig(SecurityConfig(pinHash: newHash));
      _newPinCtrl.clear();
    }

    if (mounted) {
      displayInfoBar(
        context,
        builder: (context, close) => InfoBar(
          title: const Text('Configurations Updated'),
          content: const Text('Settings successfully written to local JSON configuration files.'),
          severity: InfoBarSeverity.success,
          onClose: close,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage.scrollable(
      header: PageHeader(
        title: const Text('System Settings & Branding Designer'),
        commandBar: FilledButton(
          onPressed: _saveAllSettings,
          child: const Row(
            children: [
              Icon(FluentIcons.save, size: 14),
              SizedBox(width: 6),
              Text('Save Configuration'),
            ],
          ),
        ),
      ),
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Column: Configuration Forms
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. QR Branding Designer
                  _buildSectionHeader('1. QR Branding & Visual Customizer'),
                  const SizedBox(height: 12),
                  _buildCard([
                    _buildField('Event / Organization Name', _eventNameCtrl, onChanged: (_) => _updateLivePreview()),
                    const SizedBox(height: 10),
                    _buildField('Center Logo Image Path (e.g. C:\\path\\to\\logo.png or assets/brand/event_logo.png)', _centerLogoPathCtrl, onChanged: (_) => _updateLivePreview()),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _buildField('QR Module Color (Hex)', _qrFgColorCtrl, onChanged: (_) => _updateLivePreview())),
                        const SizedBox(width: 12),
                        Expanded(child: _buildField('QR Background (Hex)', _qrBgColorCtrl, onChanged: (_) => _updateLivePreview())),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Module Shape:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
                              const SizedBox(height: 4),
                              ComboBox<String>(
                                value: _moduleShape,
                                items: const [
                                  ComboBoxItem(value: 'rounded', child: Text('Rounded Dots')),
                                  ComboBoxItem(value: 'circle', child: Text('Circles')),
                                  ComboBoxItem(value: 'square', child: Text('Squares')),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _moduleShape = val);
                                    _updateLivePreview();
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Finder Pattern Style:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
                              const SizedBox(height: 4),
                              ComboBox<String>(
                                value: _finderStyle,
                                items: const [
                                  ComboBoxItem(value: 'rounded', child: Text('Rounded Corners')),
                                  ComboBoxItem(value: 'circle', child: Text('Circular Eyes')),
                                  ComboBoxItem(value: 'square', child: Text('Standard Squares')),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _finderStyle = val);
                                    _updateLivePreview();
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Checkbox(
                          checked: _transparentBg,
                          content: const Text('Transparent Background on Export'),
                          onChanged: (val) {
                            setState(() => _transparentBg = val ?? true);
                            _updateLivePreview();
                          },
                        ),
                      ],
                    ),
                  ]),
                  const SizedBox(height: 24),

                  // 2. Database & Storage Config
                  _buildSectionHeader('2. MongoDB Atlas & Local Storage Paths'),
                  const SizedBox(height: 12),
                  _buildCard([
                    _buildField('MongoDB Connection URI (Read-Only Recommended)', _mongoUriCtrl),
                    const SizedBox(height: 10),
                    _buildField('Database Name', _dbNameCtrl),
                    const SizedBox(height: 10),
                    _buildField('Local Target Output Folder (for Rendered PNGs)', _outDirCtrl),
                  ]),
                  const SizedBox(height: 24),

                  // 3. SMTP Settings
                  _buildSectionHeader('3. Transactional SMTP Mail Server'),
                  const SizedBox(height: 12),
                  _buildCard([
                    Row(
                      children: [
                        Expanded(flex: 3, child: _buildField('SMTP Host Server', _smtpHostCtrl)),
                        const SizedBox(width: 12),
                        Expanded(flex: 1, child: _buildField('Port', _smtpPortCtrl)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _buildField('SMTP Username / Email', _smtpUserCtrl)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildField('App Password / API Key', _smtpPassCtrl, obscure: true)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _buildField('Sender Display Name', _smtpFromNameCtrl)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildField('Sender Email Address', _smtpFromEmailCtrl)),
                      ],
                    ),
                  ]),
                  const SizedBox(height: 24),

                  // 4. Security PIN Settings
                  _buildSectionHeader('4. Local Administrator Authentication'),
                  const SizedBox(height: 12),
                  _buildCard([
                    _buildField('Change Administrator Master PIN / Password', _newPinCtrl, obscure: true),
                  ]),
                ],
              ),
            ),
            const SizedBox(width: 24),

            // Right Column: Live QR Branding Designer Preview
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text('Live QR Pass Preview', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                    const SizedBox(height: 4),
                    const Text('Real-time rendering with active branding tokens', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary), textAlign: TextAlign.center),
                    const SizedBox(height: 20),

                    // Canvas Container
                    Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        color: _transparentBg ? AppTheme.cardColor : _hexToColor(_qrBgColorCtrl.text),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.borderColor),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: _isGeneratingPreview
                          ? const Center(child: ProgressRing())
                          : _liveQrPreviewBytes != null
                              ? Image.memory(_liveQrPreviewBytes!)
                              : const Center(child: Text('Rendering preview...')),
                    ),
                    const SizedBox(height: 16),
                    Text(_eventNameCtrl.text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary)),
                    const Text('TECH26-00001 • Sample Pass', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary));
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, {bool obscure = false, Function(String)? onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
        const SizedBox(height: 4),
        TextBox(
          controller: ctrl,
          obscureText: obscure,
          onChanged: onChanged,
        ),
      ],
    );
  }

  static Color _hexToColor(String hex) {
    try {
      final clean = hex.replaceAll('#', '').trim();
      if (clean.length == 6) {
        return Color(int.parse('FF$clean', radix: 16));
      }
    } catch (_) {}
    return Colors.white;
  }
}
