import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minha_biblioteca/data/repositories/auth_repository.dart';
import 'package:minha_biblioteca/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:minha_biblioteca/features/auth/views/login_view.dart';
import 'package:minha_biblioteca/features/auth/views/reset_password_view.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Login exibe campos e valida dados vazios', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthViewModel(AuthRepository(firebaseAvailable: false)),
        child: const MaterialApp(home: LoginView()),
      ),
    );

    expect(find.text('Minha Biblioteca'), findsOneWidget);
    expect(find.byKey(const Key('emailField')), findsOneWidget);
    expect(find.byKey(const Key('passwordField')), findsOneWidget);

    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pump();

    expect(find.text('Informe o e-mail.'), findsOneWidget);
  });

  testWidgets('Modo demonstrativo informa que não envia e-mail de reset', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthViewModel(AuthRepository(firebaseAvailable: false)),
        child: const MaterialApp(home: ResetPasswordView()),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'teste@exemplo.com');
    await tester.tap(find.text('Enviar recuperação'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'A recuperação por e-mail exige Firebase Authentication configurado.',
      ),
      findsOneWidget,
    );
  });
}
