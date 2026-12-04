import 'package:flutter_test/flutter_test.dart';
import 'package:minha_biblioteca/core/utils/app_error.dart';
import 'package:minha_biblioteca/data/repositories/auth_repository.dart';
import 'package:minha_biblioteca/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('modo demo restaura a sessão e nunca armazena a senha', () async {
    final firstRepository = AuthRepository(firebaseAvailable: false);
    expect(await firstRepository.authStateChanges().first, isNull);

    await firstRepository.signIn('teste@exemplo.com', 'segredo123');

    final stored = await SharedPreferences.getInstance();
    expect(stored.getBool('demo_authenticated'), isTrue);
    expect(stored.getString('password'), isNull);

    final restartedRepository = AuthRepository(firebaseAvailable: false);
    expect(await restartedRepository.authStateChanges().first, 'demo-user');

    await restartedRepository.signOut();
    final loggedOutRepository = AuthRepository(firebaseAvailable: false);
    expect(await loggedOutRepository.authStateChanges().first, isNull);
  });

  test('recuperação de senha informa que demo não envia e-mail', () async {
    final repository = AuthRepository(firebaseAvailable: false);
    await expectLater(
      repository.sendPasswordReset('teste@exemplo.com'),
      throwsA(
        isA<AppError>().having(
          (error) => error.message,
          'message',
          contains('exige Firebase'),
        ),
      ),
    );
  });

  test('viewmodel apresenta modo demonstrativo e login muda estado', () async {
    final viewModel = AuthViewModel(AuthRepository(firebaseAvailable: false));
    await Future<void>.delayed(Duration.zero);
    expect(viewModel.isReady, isTrue);
    expect(viewModel.modeLabel, 'Modo demonstrativo local');

    expect(await viewModel.signIn('teste@exemplo.com', 'segredo123'), isTrue);
    expect(viewModel.isAuthenticated, isTrue);

    await viewModel.signOut();
    expect(viewModel.isAuthenticated, isFalse);
    viewModel.dispose();
  });
}
