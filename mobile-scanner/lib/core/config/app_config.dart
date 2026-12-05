import 'dart:io';

class AppConfig {
  static const String appName = 'Technika Volunteer Scanner';
  static const String appVersion = '1.0.0';

  // Default Backend URL
  // 10.0.2.2 is the special alias to host localhost in Android Emulator
  // 127.0.0.1 for iOS simulator
  static String get defaultBaseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:4000';
    }
    return 'http://localhost:4000';
  }

  static const String defaultAdminApiKey = 'YOUR_ADMIN_API_KEY';
}
