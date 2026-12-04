import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/app_error.dart';
import '../models/book_model.dart';

class BookRepository {
  BookRepository({required this.firebaseAvailable});

  static const _demoUid = 'demo-user';
  static const _demoBooksKeyPrefix = 'demo_books_';

  final bool firebaseAvailable;
  final Map<String, StreamController<List<BookModel>>> _demoStreams = {};

  CollectionReference<Map<String, dynamic>> _collection(String uid) {
    if (!firebaseAvailable) {
      throw StateError('Firestore indisponível no modo demonstrativo.');
    }
    if (uid.isEmpty || FirebaseAuth.instance.currentUser?.uid != uid) {
      throw AppError(
        'A sessão não corresponde ao usuário solicitado.',
        type: AppErrorType.authentication,
      );
    }
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('books');
  }

  Future<List<BookModel>> getBooks(String uid) async {
    if (!firebaseAvailable) return _readDemoBooks(uid);
    try {
      final snapshot = await _collection(uid)
          .orderBy('updatedAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => BookModel.fromMap(doc.data(), id: doc.id))
          .toList();
    } on FirebaseException catch (error) {
      throw _firestoreError(error);
    }
  }

  Stream<List<BookModel>> watchBooks(String uid) {
    if (!firebaseAvailable) return _watchDemoBooks(uid);
    try {
      return _collection(uid)
          .orderBy('updatedAt', descending: true)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => BookModel.fromMap(doc.data(), id: doc.id))
                .toList(),
          )
          .handleError((Object error) {
            if (error is FirebaseException) throw _firestoreError(error);
            throw AppError(
              'Não foi possível acompanhar sua biblioteca.',
              type: AppErrorType.unknown,
            );
          });
    } on AppError catch (error) {
      return Stream<List<BookModel>>.error(error);
    } on FirebaseException catch (error) {
      return Stream<List<BookModel>>.error(_firestoreError(error));
    }
  }

  Future<String> addBook(String uid, BookModel book) async {
    _validateBook(book);
    if (!firebaseAvailable) {
      _ensureDemoUid(uid);
      final id = 'demo-${DateTime.now().microsecondsSinceEpoch}';
      final books = await _readDemoBooks(uid);
      books.add(book.copyWith(id: id));
      await _writeDemoBooks(uid, books);
      return id;
    }
    try {
      final doc = await _collection(uid).add(book.toFirestoreMap());
      return doc.id;
    } on FirebaseException catch (error) {
      throw _firestoreError(error);
    }
  }

  Future<void> updateBook(String uid, String id, BookModel book) async {
    _validateBook(book);
    if (!firebaseAvailable) {
      _ensureDemoUid(uid);
      final books = await _readDemoBooks(uid);
      final index = books.indexWhere((item) => item.id == id);
      if (index < 0) {
        throw AppError('O livro não existe na biblioteca.');
      }
      books[index] = book.copyWith(id: id);
      await _writeDemoBooks(uid, books);
      return;
    }
    try {
      await _collection(uid).doc(id).update(book.toFirestoreMap());
    } on FirebaseException catch (error) {
      throw _firestoreError(error);
    }
  }

  Future<void> deleteBook(String uid, String id) async {
    if (!firebaseAvailable) {
      _ensureDemoUid(uid);
      final books = await _readDemoBooks(uid);
      final previousLength = books.length;
      books.removeWhere((book) => book.id == id);
      if (books.length == previousLength) {
        throw AppError('O livro não existe na biblioteca.');
      }
      await _writeDemoBooks(uid, books);
      return;
    }
    try {
      await _collection(uid).doc(id).delete();
    } on FirebaseException catch (error) {
      throw _firestoreError(error);
    }
  }

  Stream<List<BookModel>> _watchDemoBooks(String uid) async* {
    _ensureDemoUid(uid);
    yield await _readDemoBooks(uid);
    yield* _demoStreams
        .putIfAbsent(
          uid,
          () => StreamController<List<BookModel>>.broadcast(sync: true),
        )
        .stream;
  }

  Future<List<BookModel>> _readDemoBooks(String uid) async {
    _ensureDemoUid(uid);
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString('$_demoBooksKeyPrefix$uid');
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List || !decoded.every((item) => item is Map)) {
        throw const FormatException('Invalid books cache');
      }
      return decoded
          .cast<Map>()
          .map(
            (item) => BookModel.fromMap(
              Map<String, dynamic>.from(item),
              id: item['id']?.toString() ?? '',
            ),
          )
          .toList();
    } on FormatException {
      throw AppError(
        'Os dados locais da biblioteca estão inválidos.',
        type: AppErrorType.unknown,
      );
    }
  }

  Future<void> _writeDemoBooks(String uid, List<BookModel> books) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      '$_demoBooksKeyPrefix$uid',
      jsonEncode([
        for (final book in books) {...book.toJson(), 'id': book.id},
      ]),
    );
    final stream = _demoStreams[uid];
    if (stream != null && !stream.isClosed) {
      stream.add(List<BookModel>.unmodifiable(books));
    }
  }

  void _ensureDemoUid(String uid) {
    if (uid != _demoUid) {
      throw AppError(
        'UID inválido para o modo demonstrativo.',
        type: AppErrorType.authentication,
      );
    }
  }

  void _validateBook(BookModel book) {
    if (book.title.trim().isEmpty || book.title.length > 300) {
      throw AppError(
        'O título é obrigatório e deve ter até 300 caracteres.',
        type: AppErrorType.validation,
      );
    }
    if (book.author.length > 2000 || book.notes.length > 10000) {
      throw AppError(
        'Autor ou observações excedem o limite permitido.',
        type: AppErrorType.validation,
      );
    }
    if (book.year != null &&
        (book.year! < 0 || book.year! > DateTime.now().year + 1)) {
      throw AppError(
        'O ano informado é inválido.',
        type: AppErrorType.validation,
      );
    }
  }

  AppError _firestoreError(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
      case 'unauthenticated':
        return AppError(
          'O Firebase negou o acesso a esta biblioteca. Verifique a sessão e as regras.',
          type: AppErrorType.authentication,
        );
      case 'unavailable':
      case 'deadline-exceeded':
        return AppError(
          'Sem conexão com o Firestore. Os dados já sincronizados podem continuar disponíveis offline.',
          type: AppErrorType.network,
        );
      case 'not-found':
        return AppError('O livro não foi encontrado.');
      default:
        return AppError(
          'Falha no Firestore (${error.code}). Tente novamente.',
          type: AppErrorType.unknown,
        );
    }
  }
}
