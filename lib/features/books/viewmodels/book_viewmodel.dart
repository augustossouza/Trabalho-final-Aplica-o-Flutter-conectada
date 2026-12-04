import 'package:flutter/foundation.dart';

import '../../../core/utils/app_error.dart';
import '../../../core/utils/view_state.dart';
import '../../../data/models/book_model.dart';
import '../../../data/repositories/book_repository.dart';

class BookViewModel extends ChangeNotifier {
  BookViewModel(this._repository);
  final BookRepository _repository;

  ViewStatus status = ViewStatus.initial;
  String? errorMessage;

  Future<bool> save(String uid, BookModel book, {String? id}) async {
    status = ViewStatus.loading;
    errorMessage = null;
    notifyListeners();
    try {
      if (id == null) {
        await _repository.addBook(uid, book);
      } else {
        await _repository.updateBook(uid, id, book);
      }
      status = ViewStatus.success;
      notifyListeners();
      return true;
    } on Object catch (error) {
      status = ViewStatus.error;
      errorMessage = error is AppError
          ? error.message
          : 'Não foi possível salvar o livro.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> delete(String uid, String id) async {
    try {
      await _repository.deleteBook(uid, id);
      return true;
    } on Object catch (error) {
      errorMessage = error is AppError
          ? error.message
          : 'Não foi possível excluir o livro.';
      status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }
}
