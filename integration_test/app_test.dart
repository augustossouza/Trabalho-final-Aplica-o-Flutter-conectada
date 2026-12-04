import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minha_biblioteca/data/models/book_model.dart';
import 'package:minha_biblioteca/data/repositories/auth_repository.dart';
import 'package:minha_biblioteca/data/repositories/book_repository.dart';
import 'package:minha_biblioteca/data/services/open_library_service.dart';
import 'package:minha_biblioteca/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:minha_biblioteca/features/auth/views/auth_gate.dart';
import 'package:minha_biblioteca/features/books/viewmodels/book_viewmodel.dart';
import 'package:minha_biblioteca/features/books/viewmodels/library_viewmodel.dart';
import 'package:minha_biblioteca/features/books/viewmodels/search_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('fluxo demo: login, busca, CRUD, logout e sessão persistida', (
    tester,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('demo_authenticated', false);
    await preferences.setString('demo_books_demo-user', '[]');

    final authRepository = AuthRepository(firebaseAvailable: false);
    final bookRepository = BookRepository(firebaseAvailable: false);
    final authViewModel = AuthViewModel(authRepository);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authViewModel),
          ChangeNotifierProvider(
            create: (_) => LibraryViewModel(bookRepository),
          ),
          ChangeNotifierProvider(create: (_) => BookViewModel(bookRepository)),
          ChangeNotifierProvider(
            create: (_) => SearchViewModel(_FakeOpenLibrary()),
          ),
        ],
        child: const MaterialApp(home: AuthGate()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Modo demonstrativo'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('emailField')),
      'teste@exemplo.com',
    );
    await tester.enterText(find.byKey(const Key('passwordField')), 'senha123');
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();
    expect(find.text('Resumo da leitura'), findsOneWidget);

    await tester.tap(find.byKey(const Key('searchNavigation')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('searchTitleField')),
      'Livro E2E',
    );
    await tester.tap(find.byKey(const Key('searchSubmitButton')));
    await tester.pumpAndSettle();
    expect(find.text('Livro E2E'), findsOneWidget);
    await tester.tap(find.text('Livro E2E').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveBookButton')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('libraryNavigation')));
    await tester.pumpAndSettle();
    expect(find.text('Livro E2E'), findsOneWidget);

    await tester.tap(find.text('Livro E2E'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<ReadingStatus>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Concluído').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveBookButton')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Concluído'), findsOneWidget);

    await tester.drag(find.text('Livro E2E'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Livro E2E'), findsNothing);

    await tester.tap(find.byKey(const Key('profileNavigation')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logoutButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('loginButton')), findsOneWidget);

    final restartedRepository = AuthRepository(firebaseAvailable: false);
    expect(await restartedRepository.authStateChanges().first, isNull);
    authViewModel.dispose();
  });
}

class _FakeOpenLibrary implements OpenLibrarySearchSource {
  @override
  Future<OpenLibrarySearchResult> search(
    String title, {
    String author = '',
  }) async => OpenLibrarySearchResult([
    BookModel(title: 'Livro E2E', author: 'Autoria fictícia'),
  ], fromCache: false);
}
