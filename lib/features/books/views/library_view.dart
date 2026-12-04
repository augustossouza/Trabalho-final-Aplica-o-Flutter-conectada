import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/view_state.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../../shared/widgets/app_states.dart';
import '../viewmodels/library_viewmodel.dart';
import '../viewmodels/book_viewmodel.dart';
import 'book_form_view.dart';

class LibraryView extends StatelessWidget {
  const LibraryView({super.key});

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryViewModel>();
    final auth = context.watch<AuthViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Minha biblioteca')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addBookButton'),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BookFormView()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Adicionar'),
      ),
      body: switch (library.status) {
        ViewStatus.loading => const LoadingView(),
        ViewStatus.error => ErrorView(
          message: library.errorMessage ?? 'Erro ao carregar.',
          onRetry: () {
            final uid = auth.currentUid;
            if (uid != null) library.load(uid);
          },
        ),
        ViewStatus.empty => const EmptyView(
          message: 'Sua biblioteca está vazia. Adicione seu primeiro livro.',
        ),
        ViewStatus.initial => const LoadingView(),
        ViewStatus.success => ListView.builder(
          key: const Key('libraryList'),
          itemCount: library.books.length,
          itemBuilder: (context, index) {
            final book = library.books[index];
            return Dismissible(
              key: ValueKey(book.id),
              direction: DismissDirection.endToStart,
              confirmDismiss: (_) async =>
                  await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Excluir livro'),
                      content: const Text('Deseja remover este livro?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancelar'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Excluir'),
                        ),
                      ],
                    ),
                  ) ??
                  false,
              onDismissed: (_) {
                final uid = auth.currentUid;
                if (uid != null) {
                  context.read<BookViewModel>().delete(uid, book.id);
                }
              },
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                color: Theme.of(context).colorScheme.error,
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.menu_book)),
                title: Text(book.title),
                subtitle: Text(
                  '${book.author.isEmpty ? 'Autor não informado' : book.author} • ${book.status.label}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        BookFormView(initialBook: book, bookId: book.id),
                  ),
                ),
              ),
            );
          },
        ),
      },
    );
  }
}
