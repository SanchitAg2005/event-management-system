import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'secure_storage_service.dart';

class DeviceTelemetry {
  final String deviceId;
  final String deviceModel;
  final String platform;
  final String appVersion;

  DeviceTelemetry({
    required this.deviceId,
    required this.deviceModel,
    required this.platform,
    required this.appVersion,
  });

  Map<String, dynamic> toJson() => {
        'deviceId': deviceId,
        'deviceModel': deviceModel,
        'platform': platform,
        'appVersion': appVersion,
      };
}

class DeviceInfoService {
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  final SecureStorageService _storage = SecureStorageService();

  Future<DeviceTelemetry> getDeviceTelemetry() async {
    String deviceModel = 'Generic Device';
    String platform = Platform.operatingSystem;
    String appVersion = '1.0.0';

    // Permanent hardware-backed UUID
    final permanentUuid = await _storage.getOrCreateDeviceUuid();

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      appVersion = '${packageInfo.version}+${packageInfo.buildNumber}';
    } catch (_) {}

    try {
      if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        deviceModel = '${androidInfo.manufacturer} ${androidInfo.model}';
        platform = 'Android ${androidInfo.version.release} (SDK ${androidInfo.version.sdkInt})';
      } else if (Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        deviceModel = iosInfo.utsname.machine;
        platform = 'iOS ${iosInfo.systemVersion}';
      }
    } catch (_) {}

    return DeviceTelemetry(
      deviceId: permanentUuid,
      deviceModel: deviceModel,
      platform: platform,
      appVersion: appVersion,
    );
  }
}
