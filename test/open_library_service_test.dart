import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:minha_biblioteca/core/utils/app_error.dart';
import 'package:minha_biblioteca/data/services/open_library_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('consulta real converte livros e os retorna do cache offline', () async {
    var online = true;
    var requestCount = 0;
    final client = MockClient((request) async {
      requestCount++;
      expect(request.url.queryParameters['title'], 'Dom Casmurro');
      expect(request.url.queryParameters['author'], 'Machado de Assis');
      return http.Response(
        jsonEncode({
          'docs': [
            {
              'key': '/works/OL1W',
              'title': 'Dom Casmurro',
              'author_name': ['Machado de Assis'],
              'first_publish_year': 1899,
            },
          ],
        }),
        200,
      );
    });
    final service = OpenLibraryService(
      client: client,
      connectivityCheck: () async =>
          online ? [ConnectivityResult.wifi] : [ConnectivityResult.none],
    );

    final liveResult = await service.search(
      'Dom Casmurro',
      author: 'Machado de Assis',
    );
    expect(liveResult.fromCache, isFalse);
    expect(liveResult.books.single.year, 1899);

    online = false;
    final cachedResult = await service.search(
      'Dom Casmurro',
      author: 'Machado de Assis',
    );
    expect(cachedResult.fromCache, isTrue);
    expect(cachedResult.books.single.title, 'Dom Casmurro');
    expect(requestCount, 1);
  });

  test('retorna estado vazio real e não inventa resultados', () async {
    final service = OpenLibraryService(
      client: MockClient((_) async => http.Response('{"docs":[]}', 200)),
      connectivityCheck: () async => [ConnectivityResult.wifi],
    );

    final result = await service.search('Título inexistente');
    expect(result.books, isEmpty);
    expect(result.fromCache, isFalse);
  });

  test(
    'erro HTTP é explícito e resposta malformada não vira sucesso',
    () async {
      final service = OpenLibraryService(
        client: MockClient((_) async => http.Response('indisponível', 503)),
        connectivityCheck: () async => [ConnectivityResult.wifi],
      );

      await expectLater(
        service.search('Livro'),
        throwsA(
          isA<AppError>().having(
            (error) => error.message,
            'message',
            contains('503'),
          ),
        ),
      );
    },
  );

  test(
    'sem internet e sem cache apresenta erro, sem dados simulados',
    () async {
      final service = OpenLibraryService(
        client: MockClient((_) async => fail('não deveria chamar a rede')),
        connectivityCheck: () async => [ConnectivityResult.none],
      );

      await expectLater(
        service.search('Livro'),
        throwsA(
          isA<AppError>().having(
            (error) => error.message,
            'message',
            contains('nenhum resultado salvo'),
          ),
        ),
      );
    },
  );

  test(
    'erro de transporte recupera resultado salvo para a mesma busca',
    () async {
      final serviceWithResponse = OpenLibraryService(
        client: MockClient(
          (_) async => http.Response(
            '{"docs":[{"title":"Cacheado","key":"/works/OL2W"}]}',
            200,
          ),
        ),
        connectivityCheck: () async => [ConnectivityResult.wifi],
      );
      await serviceWithResponse.search('Cacheado');

      final serviceWithoutNetwork = OpenLibraryService(
        client: MockClient((_) async => throw http.ClientException('offline')),
        connectivityCheck: () async => [ConnectivityResult.wifi],
      );
      final result = await serviceWithoutNetwork.search('Cacheado');

      expect(result.fromCache, isTrue);
      expect(result.books.single.title, 'Cacheado');
    },
  );

  test('JSON malformado resulta em erro, não em livros fabricados', () async {
    final service = OpenLibraryService(
      client: MockClient((_) async => http.Response('{"docs":[', 200)),
      connectivityCheck: () async => [ConnectivityResult.wifi],
    );

    await expectLater(service.search('Livro'), throwsA(isA<AppError>()));
  });
}
