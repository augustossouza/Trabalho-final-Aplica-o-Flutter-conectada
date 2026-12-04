import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/utils/app_error.dart';
import '../../../core/utils/view_state.dart';
import '../../../data/models/book_model.dart';
import '../../../data/repositories/book_repository.dart';

class LibraryViewModel extends ChangeNotifier {
  LibraryViewModel(this._repository);

  final BookRepository _repository;
  ViewStatus status = ViewStatus.initial;
  String? errorMessage;
  List<BookModel> books = [];
  StreamSubscription<List<BookModel>>? _subscription;

  int get finishedCount =>
      books.where((book) => book.status == ReadingStatus.finished).length;

  Future<void> load(String uid) async {
    status = ViewStatus.loading;
    errorMessage = null;
    notifyListeners();
    await _subscription?.cancel();
    _subscription = _repository
        .watchBooks(uid)
        .listen(
          (items) {
            books = items;
            status = items.isEmpty ? ViewStatus.empty : ViewStatus.success;
            notifyListeners();
          },
          onError: (Object error) {
            status = ViewStatus.error;
            errorMessage = error is AppError
                ? error.message
                : 'Erro ao carregar.';
            notifyListeners();
          },
        );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
