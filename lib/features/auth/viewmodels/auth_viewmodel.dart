import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/utils/app_error.dart';
import '../../../core/utils/view_state.dart';
import '../../../data/repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository) {
    _subscription = _repository.authStateChanges().listen(
      (uid) {
        currentUid = uid;
        isReady = true;
        if (status != ViewStatus.loading) {
          status = ViewStatus.initial;
        }
        notifyListeners();
      },
      onError: (Object error) {
        isReady = true;
        status = ViewStatus.error;
        errorMessage = error is AppError
            ? error.message
            : 'Não foi possível restaurar a sessão.';
        notifyListeners();
      },
    );
  }

  final AuthRepository _repository;
  StreamSubscription<String?>? _subscription;

  ViewStatus status = ViewStatus.initial;
  String? errorMessage;
  String? currentUid;
  bool isReady = false;
  bool get firebaseAvailable => _repository.firebaseAvailable;
  String get modeLabel => _repository.modeLabel;

  bool get isAuthenticated => currentUid != null && currentUid!.isNotEmpty;

  Future<bool> signIn(String email, String password) async {
    status = ViewStatus.loading;
    errorMessage = null;
    notifyListeners();
    try {
      await _repository.signIn(email, password);
      status = ViewStatus.success;
      currentUid = _repository.currentUid;
      if (currentUid!.isEmpty) {
        throw AppError(
          'A autenticação terminou sem uma sessão ativa.',
          type: AppErrorType.authentication,
        );
      }
      notifyListeners();
      return true;
    } on Object catch (error) {
      status = ViewStatus.error;
      errorMessage = error is AppError
          ? error.message
          : 'Não foi possível entrar. Tente novamente.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp(String email, String password) async {
    status = ViewStatus.loading;
    errorMessage = null;
    notifyListeners();
    try {
      await _repository.signUp(email, password);
      status = ViewStatus.success;
      currentUid = _repository.currentUid;
      if (currentUid!.isEmpty) {
        throw AppError(
          'A conta foi criada, mas a sessão não pôde ser iniciada.',
          type: AppErrorType.authentication,
        );
      }
      notifyListeners();
      return true;
    } on Object catch (error) {
      status = ViewStatus.error;
      errorMessage = error is AppError
          ? error.message
          : 'Não foi possível criar a conta. Tente novamente.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    status = ViewStatus.loading;
    errorMessage = null;
    notifyListeners();
    try {
      await _repository.sendPasswordReset(email);
      status = ViewStatus.success;
      notifyListeners();
      return true;
    } on Object catch (error) {
      status = ViewStatus.error;
      errorMessage = error is AppError
          ? error.message
          : 'Não foi possível enviar a recuperação.';
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    status = ViewStatus.loading;
    errorMessage = null;
    notifyListeners();
    try {
      await _repository.signOut();
      currentUid = null;
      status = ViewStatus.initial;
    } on Object catch (error) {
      status = ViewStatus.error;
      errorMessage = error is AppError
          ? error.message
          : 'Não foi possível encerrar a sessão.';
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
