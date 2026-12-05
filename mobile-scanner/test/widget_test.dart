import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:technika_volunteer_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:technika_volunteer_app/features/auth/presentation/views/login_view.dart';
import 'package:flutter/material.dart';

class FakeAuthController extends StateNotifier<AuthState> implements AuthController {
  FakeAuthController() : super(AuthState(status: AuthStateStatus.unauthenticated));

  @override
  Future<void> checkExistingSession() async {}

  @override
  Future<bool> login(String volunteerId, String password) async => true;

  @override
  Future<bool> logout() async => true;
}

void main() {
  testWidgets('LoginView renders volunteer input fields', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith((ref) => FakeAuthController()),
        ],
        child: const MaterialApp(
          home: LoginView(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('TECHNIKA MGT'), findsOneWidget);
    expect(find.text('Volunteer Terminal & Admin Suite'), findsOneWidget);
    expect(find.text('SIGN IN & SYNC EVENT'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });
}
