import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minha_biblioteca/core/utils/app_error.dart';
import 'package:minha_biblioteca/core/utils/validators.dart';
import 'package:minha_biblioteca/data/models/book_model.dart';
import 'package:minha_biblioteca/data/repositories/book_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('BookModel', () {
    test('converte dados da Open Library', () {
      final book = BookModel.fromOpenLibrary({
        'key': '/works/OL1W',
        'title': 'Dom Casmurro',
        'author_name': ['Machado de Assis'],
        'first_publish_year': 1899,
        'cover_i': 123,
      });

      expect(book.title, 'Dom Casmurro');
      expect(book.author, 'Machado de Assis');
      expect(book.year, 1899);
      expect(book.coverUrl, contains('123-M.jpg'));
    });

    test('serializa e restaura livro', () {
      final original = BookModel(
        id: 'b1',
        title: 'Teste',
        status: ReadingStatus.finished,
        notes: 'Concluído',
      );
      final restored = BookModel.fromMap(original.toJson(), id: 'b1');

      expect(restored.title, 'Teste');
      expect(restored.status, ReadingStatus.finished);
      expect(restored.notes, 'Concluído');
      expect(restored.updatedAt, original.updatedAt);
      expect(
        BookModel.fromMap({
          ...original.toFirestoreMap(),
          'updatedAt': Timestamp.fromDate(original.updatedAt),
        }).updatedAt,
        original.updatedAt,
      );
      expect(
        () => BookModel.fromMap({'title': 'Sem data'}),
        throwsFormatException,
      );
    });
  });

  test('validadores rejeitam dados inválidos', () {
    expect(Validators.email(''), isNotNull);
    expect(Validators.email('aluno@teste.com'), isNull);
    expect(Validators.password('123'), isNotNull);
    expect(Validators.password('123456'), isNull);
    expect(Validators.isValidYear('ano'), isFalse);
  });

  test('repositório falso cria, lista, atualiza e exclui livro', () async {
    final repository = BookRepository(firebaseAvailable: false);
    final id = await repository.addBook(
      'demo-user',
      BookModel(title: 'Livro de teste'),
    );

    expect((await repository.getBooks('demo-user')).length, 1);
    expect(
      (await BookRepository(firebaseAvailable: false).getBooks('demo-user'))
          .single
          .title,
      'Livro de teste',
    );

    await repository.updateBook(
      'demo-user',
      id,
      BookModel(title: 'Livro atualizado', status: ReadingStatus.finished),
    );
    expect(
      (await repository.getBooks('demo-user')).first.status,
      ReadingStatus.finished,
    );

    await repository.deleteBook('demo-user', id);
    expect(await repository.getBooks('demo-user'), isEmpty);
  });

  test('repositório rejeita UID não demo e dados inválidos', () async {
    final repository = BookRepository(firebaseAvailable: false);
    await expectLater(
      repository.getBooks('another-user'),
      throwsA(isA<AppError>()),
    );
    await expectLater(
      repository.addBook('demo-user', BookModel(title: '   ')),
      throwsA(isA<AppError>()),
    );
  });
}
