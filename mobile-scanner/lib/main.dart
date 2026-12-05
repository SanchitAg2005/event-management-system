import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/config_manager.dart';
import 'core/services/logger_service.dart';
import 'core/services/device_info_service.dart';
import 'core/services/secure_storage_service.dart';
import 'core/services/food_mesh_sync_service.dart';
import 'core/database/app_database.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Load modular configuration files & inject build-time secrets
  await ConfigManager().initialize();

  // 2. Clean diagnostic logs older than 7 days
  final db = AppDatabase();
  final logger = LoggerService(db);
  await logger.purgeOldLogs();

  // 3. Initialize Food Master Hub Authority or Client based on role/config
  try {
    final telemetry = await DeviceInfoService().getDeviceTelemetry();
    final isHub = await SecureStorageService().getFoodMasterHubHost() == '127.0.0.1';
    if (isHub) {
      await FoodMeshSyncService().startMasterHub(db, deviceId: telemetry.deviceId);
    }
  } catch (_) {}

  // 4. Force portrait orientation for one-handed scanner stability
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // 4. Set system UI navigation bar color for OLED dark theme
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF121212),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
      ],
      child: const TechnikaVolunteerApp(),
    ),
  );
}
