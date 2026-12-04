import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:minha_biblioteca/core/utils/view_state.dart';
import 'package:minha_biblioteca/data/models/book_model.dart';
import 'package:minha_biblioteca/data/services/open_library_service.dart';
import 'package:minha_biblioteca/features/books/viewmodels/search_viewmodel.dart';

void main() {
  test('viewmodel percorre loading para success com resultados', () async {
    final completer = Completer<OpenLibrarySearchResult>();
    final viewModel = SearchViewModel(
      _FakeSearchSource(() => completer.future),
    );

    final pending = viewModel.search('Livro');
    expect(viewModel.status, ViewStatus.loading);
    completer.complete(
      OpenLibrarySearchResult([BookModel(title: 'Livro')], fromCache: false),
    );
    await pending;

    expect(viewModel.status, ViewStatus.success);
    expect(viewModel.books.single.title, 'Livro');
  });

  test('viewmodel diferencia resultados vazios e erros', () async {
    final viewModel = SearchViewModel(
      _FakeSearchSource(
        () async => OpenLibrarySearchResult([], fromCache: false),
      ),
    );
    await viewModel.search('Nada');
    expect(viewModel.status, ViewStatus.empty);

    final failingViewModel = SearchViewModel(
      _FakeSearchSource(() async => throw Exception('offline')),
    );
    await failingViewModel.search('Livro');
    expect(failingViewModel.status, ViewStatus.error);
    expect(failingViewModel.errorMessage, isNotEmpty);
  });
}

class _FakeSearchSource implements OpenLibrarySearchSource {
  _FakeSearchSource(this.handler);
  final Future<OpenLibrarySearchResult> Function() handler;

  @override
  Future<OpenLibrarySearchResult> search(String title, {String author = ''}) =>
      handler();
}
