import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/app_error.dart';

class AuthRepository {
  AuthRepository({required this.firebaseAvailable});

  static const _demoSessionKey = 'demo_authenticated';
  static const _demoUid = 'demo-user';

  final bool firebaseAvailable;
  final StreamController<String?> _demoController =
      StreamController<String?>.broadcast();
  bool _demoAuthenticated = false;

  String get modeLabel =>
      firebaseAvailable ? 'Firebase configurado' : 'Modo demonstrativo local';

  Stream<String?> authStateChanges() {
    if (firebaseAvailable) {
      return FirebaseAuth.instance.authStateChanges().map((user) => user?.uid);
    }

    return _demoSessionChanges();
  }

  Stream<String?> _demoSessionChanges() async* {
    final preferences = await SharedPreferences.getInstance();
    _demoAuthenticated = preferences.getBool(_demoSessionKey) ?? false;
    yield _demoAuthenticated ? _demoUid : null;
    yield* _demoController.stream;
  }

  String get currentUid {
    if (!firebaseAvailable) return _demoUid;
    return FirebaseAuth.instance.currentUser?.uid ?? '';
  }

  Future<void> signIn(String email, String password) async {
    if (firebaseAvailable) {
      try {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        return;
      } on FirebaseAuthException catch (error) {
        throw AppError(_authMessage(error), type: AppErrorType.authentication);
      }
    }

    await _setDemoSession(true);
  }

  Future<void> signUp(String email, String password) async {
    if (firebaseAvailable) {
      try {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        return;
      } on FirebaseAuthException catch (error) {
        throw AppError(_authMessage(error), type: AppErrorType.authentication);
      }
    }

    await _setDemoSession(true);
  }

  Future<void> sendPasswordReset(String email) async {
    if (!firebaseAvailable) {
      throw AppError(
        'A recuperação por e-mail exige Firebase Authentication configurado.',
        type: AppErrorType.authentication,
      );
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      throw AppError(_authMessage(error), type: AppErrorType.authentication);
    }
  }

  Future<void> signOut() async {
    if (firebaseAvailable) {
      try {
        await FirebaseAuth.instance.signOut();
      } on FirebaseAuthException catch (error) {
        throw AppError(_authMessage(error), type: AppErrorType.authentication);
      }
      return;
    }

    await _setDemoSession(false);
  }

  Future<void> _setDemoSession(bool authenticated) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_demoSessionKey, authenticated);
    _demoAuthenticated = authenticated;
    _demoController.add(authenticated ? _demoUid : null);
  }

  String _authMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'O endereço de e-mail é inválido.';
      case 'user-not-found':
      case 'invalid-credential':
      case 'wrong-password':
        return 'E-mail ou senha incorretos.';
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'weak-password':
        return 'A senha é muito fraca.';
      case 'network-request-failed':
        return 'Falha de internet. Tente novamente.';
      case 'too-many-requests':
        return 'Muitas tentativas. Aguarde e tente novamente.';
      default:
        return 'Não foi possível autenticar. Tente novamente.';
    }
  }
}
