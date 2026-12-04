import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minha_biblioteca/data/repositories/auth_repository.dart';
import 'package:minha_biblioteca/data/repositories/book_repository.dart';
import 'package:minha_biblioteca/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:minha_biblioteca/features/books/viewmodels/book_viewmodel.dart';
import 'package:minha_biblioteca/features/books/viewmodels/library_viewmodel.dart';
import 'package:minha_biblioteca/features/books/views/library_view.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Adicionar livro cria registro local visível na biblioteca', (
    tester,
  ) async {
    final repository = BookRepository(firebaseAvailable: false);
    final library = LibraryViewModel(repository);
    final authViewModel = AuthViewModel(
      AuthRepository(firebaseAvailable: false),
    );
    await authViewModel.signIn('teste@exemplo.com', 'senha123');
    await library.load('demo-user');

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => library),
          ChangeNotifierProvider(create: (_) => authViewModel),
          ChangeNotifierProvider(create: (_) => BookViewModel(repository)),
        ],
        child: const MaterialApp(home: LibraryView()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('biblioteca está vazia'), findsOneWidget);

    await tester.tap(find.byKey(const Key('addBookButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Livro Widget');
    await tester.tap(find.byKey(const Key('saveBookButton')));
    await tester.pumpAndSettle();

    expect(find.text('Livro Widget'), findsOneWidget);
    expect(
      (await repository.getBooks('demo-user')).single.title,
      'Livro Widget',
    );
  });
}
