import 'package:fluent_ui/fluent_ui.dart';

class AppTheme {
  // Brand Accents
  static const Color primaryColor = Color(0xFF4F46E5); // Indigo 600
  static const Color secondaryColor = Color(0xFF0284C7); // Sky 600
  static const Color accentGradientStart = Color(0xFFFBBF24); // Amber
  static const Color accentGradientEnd = Color(0xFFEF4444); // Red/Coral

  // Light Theme Surfaces & Backgrounds
  static const Color backgroundColor = Color(0xFFF8FAFC); // Slate 50 (Clean Canvas)
  static const Color surfaceColor = Color(0xFFFFFFFF); // Pure White (Cards/Panels)
  static const Color cardColor = Color(0xFFF1F5F9); // Slate 100 (Subtle Containers/Hover)
  static const Color borderColor = Color(0xFFE2E8F0); // Slate 200 (Crisp Dividers)
  static const Color borderColorDark = Color(0xFFCBD5E1); // Slate 300

  // Typography Colors
  static const Color textPrimary = Color(0xFF0F172A); // Slate 900 (High contrast bold text)
  static const Color textSecondary = Color(0xFF64748B); // Slate 500 (Subtitles/Metadata)
  static const Color textMuted = Color(0xFF94A3B8); // Slate 400

  // Status & Badge Colors (Tailored for Light Theme)
  static const Color statusSuccessBg = Color(0xFFDCFCE7); // Green 100
  static const Color statusSuccessFg = Color(0xFF15803D); // Green 700
  static const Color statusWarningBg = Color(0xFFFEF3C7); // Amber 100
  static const Color statusWarningFg = Color(0xFFB45309); // Amber 700
  static const Color statusErrorBg = Color(0xFFFEE2E2); // Red 100
  static const Color statusErrorFg = Color(0xFFB91C1C); // Red 700
  static const Color statusInfoBg = Color(0xFFDBEAFE); // Blue 100
  static const Color statusInfoFg = Color(0xFF1D4ED8); // Blue 700

  static FluentThemeData get lightTheme {
    return FluentThemeData(
      brightness: Brightness.light,
      accentColor: primaryColor.toAccentColor(),
      scaffoldBackgroundColor: backgroundColor,
      cardColor: surfaceColor,
      fontFamily: 'Segoe UI',
    );
  }

  // Fallback for dark theme if needed
  static FluentThemeData get darkTheme => lightTheme;
}
