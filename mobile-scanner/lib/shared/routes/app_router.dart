import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/views/login_view.dart';
import '../../features/scanner/presentation/views/scanner_view.dart';
import '../../features/winners/presentation/views/winner_declaration_view.dart';
import '../../features/notifications/presentation/views/notifications_view.dart';
import '../../features/settings/presentation/views/settings_view.dart';
import '../../features/shell/presentation/views/main_shell_view.dart';
import '../../features/admin/presentation/views/admin_shell_view.dart';
import '../../features/admin/presentation/views/grant_pass_view.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorScanner = GlobalKey<NavigatorState>(debugLabel: 'scanner');
final _shellNavigatorWinners = GlobalKey<NavigatorState>(debugLabel: 'winners');

final routeObserverProvider = Provider<RouteObserver<ModalRoute<void>>>((ref) {
  return RouteObserver<ModalRoute<void>>();
});

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/scanner',
    observers: [ref.watch(routeObserverProvider)],
    redirect: (context, state) {
      final isAuth = authState.status == AuthStateStatus.authenticated;
      final isLoggingIn = state.matchedLocation == '/login';
      final isAdmin = authState.isAdmin;

      if (!isAuth && !isLoggingIn) {
        return '/login';
      }

      if (isAuth && isLoggingIn) {
        return isAdmin ? '/admin' : '/scanner';
      }

      if (isAuth && isAdmin && !state.matchedLocation.startsWith('/admin') && state.matchedLocation != '/settings') {
        return '/admin';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminShellView(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsView(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsView(),
      ),
      GoRoute(
        path: '/grant-pass',
        builder: (context, state) => const GrantPassView(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellView(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _shellNavigatorScanner,
            routes: [
              GoRoute(
                path: '/scanner',
                builder: (context, state) => const ScannerView(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorWinners,
            routes: [
              GoRoute(
                path: '/winners',
                builder: (context, state) => const WinnerDeclarationView(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
