import 'package:flutter/foundation.dart';

import '../../../core/utils/app_error.dart';
import '../../../core/utils/view_state.dart';
import '../../../data/models/book_model.dart';
import '../../../data/services/open_library_service.dart';

class SearchViewModel extends ChangeNotifier {
  SearchViewModel(this._service);
  final OpenLibrarySearchSource _service;

  ViewStatus status = ViewStatus.initial;
  String? errorMessage;
  List<BookModel> books = [];
  bool fromCache = false;

  Future<void> search(String title, {String author = ''}) async {
    status = ViewStatus.loading;
    errorMessage = null;
    fromCache = false;
    notifyListeners();
    try {
      final result = await _service.search(title, author: author);
      books = result.books;
      fromCache = result.fromCache;
      status = books.isEmpty ? ViewStatus.empty : ViewStatus.success;
    } on AppError catch (error) {
      status = ViewStatus.error;
      errorMessage = error.message;
    } on Object {
      status = ViewStatus.error;
      errorMessage = 'Erro inesperado na pesquisa.';
    }
    notifyListeners();
  }
}
