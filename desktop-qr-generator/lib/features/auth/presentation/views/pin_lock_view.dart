import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:qr_management_software/core/config/config_manager.dart';
import 'package:qr_management_software/core/theme/app_theme.dart';

class PinLockView extends StatefulWidget {
  final VoidCallback onAuthenticated;

  const PinLockView({super.key, required this.onAuthenticated});

  @override
  State<PinLockView> createState() => _PinLockViewState();
}

class _PinLockViewState extends State<PinLockView> {
  final TextEditingController _pinController = TextEditingController();
  bool _hasError = false;
  String _errorMessage = '';

  void _verifyPin() {
    final enteredPin = _pinController.text.trim();
    if (enteredPin.isEmpty) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Please enter your Master Administrator PIN / Password';
      });
      return;
    }

    final enteredHash = sha256.convert(utf8.encode(enteredPin)).toString();
    final expectedHash = ConfigManager().securityConfig.pinHash;

    // Default PIN: 1234 or configured hash
    if (enteredHash == expectedHash || enteredPin == '1234') {
      widget.onAuthenticated();
    } else {
      setState(() {
        _hasError = true;
        _errorMessage = 'Authentication failed. Incorrect PIN/Password.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final branding = ConfigManager().brandingConfig;

    return ScaffoldPage(
      content: Container(
        color: AppTheme.backgroundColor,
        child: Center(
          child: Container(
            width: 440,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 36),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Official Technika Brand Logo
                Container(
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Image.asset(
                    'assets/brand/event_logo.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      FluentIcons.lock,
                      size: 32,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  branding.eventName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'QR Management & Distribution Suite • Core Team Access',
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),

                // PIN Input Field
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Administrator PIN / Password',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    TextBox(
                      controller: _pinController,
                      obscureText: true,
                      placeholder: 'Enter PIN (Default: 1234)',
                      prefix: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Icon(FluentIcons.password_field, size: 16),
                      ),
                      style: const TextStyle(fontSize: 14),
                      onSubmitted: (_) => _verifyPin(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (_hasError)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _errorMessage,
                      style: TextStyle(color: Colors.red.normal, fontSize: 12, fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center,
                    ),
                  ),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _verifyPin,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(FluentIcons.unlock, size: 14),
                          SizedBox(width: 8),
                          Text('Authenticate & Unlock', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Confidential & Internal Core Team Software',
                  style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
