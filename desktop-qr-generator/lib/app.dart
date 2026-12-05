import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection_container.dart';
import 'core/theme/app_theme.dart';
import 'core/config/config_manager.dart';
import 'features/auth/presentation/views/pin_lock_view.dart';
import 'features/shell/presentation/views/main_shell_view.dart';
import 'features/participants/presentation/bloc/participant_bloc.dart';
import 'features/qr_generator/presentation/bloc/qr_generation_bloc.dart';
import 'features/delivery/presentation/bloc/delivery_bloc.dart';

class QrManagementApp extends StatefulWidget {
  const QrManagementApp({super.key});

  @override
  State<QrManagementApp> createState() => _QrManagementAppState();
}

class _QrManagementAppState extends State<QrManagementApp> {
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    // Check if security PIN lock is enabled
    final requireAuth = ConfigManager().securityConfig.requireAuthOnStartup;
    _isAuthenticated = !requireAuth;
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ParticipantBloc>(create: (_) => sl<ParticipantBloc>()),
        BlocProvider<QrGenerationBloc>(create: (_) => sl<QrGenerationBloc>()),
        BlocProvider<DeliveryBloc>(create: (_) => sl<DeliveryBloc>()),
      ],
      child: FluentApp(
        title: 'Technika QR Management Software',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.light,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.lightTheme,
        home: _isAuthenticated
            ? MainShellView(
                onLockRequested: () => setState(() => _isAuthenticated = false),
              )
            : PinLockView(
                onAuthenticated: () => setState(() => _isAuthenticated = true),
              ),
      ),
    );
  }
}
