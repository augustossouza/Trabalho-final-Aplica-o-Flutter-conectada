import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/view_state.dart';
import '../../../data/models/book_model.dart';
import '../../shared/widgets/app_states.dart';
import '../viewmodels/search_viewmodel.dart';
import 'book_form_view.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final _title = TextEditingController();
  final _author = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    super.dispose();
  }

  void _search() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    context.read<SearchViewModel>().search(title, author: _author.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Pesquisar livros')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _title,
                  key: const Key('searchTitleField'),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  decoration: const InputDecoration(
                    labelText: 'Título',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _author,
                  decoration: const InputDecoration(
                    labelText: 'Autor (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('searchSubmitButton'),
                    onPressed: _search,
                    child: const Text('Pesquisar'),
                  ),
                ),
              ],
            ),
          ),
          if (search.fromCache)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Chip(
                avatar: Icon(Icons.cached),
                label: Text('Resultado exibido a partir do cache'),
              ),
            ),
          Expanded(
            child: switch (search.status) {
              ViewStatus.initial => const EmptyView(
                message: 'Pesquise por título e, opcionalmente, por autor.',
                icon: Icons.manage_search,
              ),
              ViewStatus.loading => const LoadingView(
                message: 'Consultando a Open Library...',
              ),
              ViewStatus.empty => const EmptyView(
                message: 'Nenhum livro encontrado.',
                icon: Icons.search_off,
              ),
              ViewStatus.error => ErrorView(
                message: search.errorMessage ?? 'Erro na pesquisa.',
                onRetry: _search,
              ),
              ViewStatus.success => ListView.builder(
                key: const Key('searchResults'),
                itemCount: search.books.length,
                itemBuilder: (context, index) {
                  final book = search.books[index];
                  return _SearchResultTile(book: book);
                },
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({required this.book});
  final BookModel book;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: book.coverUrl == null
          ? const Icon(Icons.book_outlined)
          : ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.network(
                book.coverUrl!,
                width: 48,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(Icons.book),
              ),
            ),
      title: Text(book.title),
      subtitle: Text(
        [
          if (book.author.isNotEmpty) book.author,
          if (book.year != null) '${book.year}',
        ].join(' • '),
      ),
      trailing: const Icon(Icons.add_circle_outline),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BookFormView(initialBook: book)),
      ),
    );
  }
}
