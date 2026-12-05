import 'package:fluent_ui/fluent_ui.dart';
import 'package:qr_management_software/app.dart';
import 'package:qr_management_software/core/di/injection_container.dart';
import 'package:qr_management_software/core/logging/app_logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Logger and Dependency Injection
  await AppLogger.initialize();
  await initServiceLocator();

  AppLogger.info('Technika QR Management Software starting up...');

  runApp(const QrManagementApp());
}
