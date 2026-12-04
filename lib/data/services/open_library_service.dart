import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/app_error.dart';
import '../models/book_model.dart';

abstract interface class OpenLibrarySearchSource {
  Future<OpenLibrarySearchResult> search(String title, {String author = ''});
}

class OpenLibraryService implements OpenLibrarySearchSource {
  OpenLibraryService({
    http.Client? client,
    Future<List<ConnectivityResult>> Function()? connectivityCheck,
  }) : _client = client ?? http.Client(),
       _connectivityCheck =
           connectivityCheck ?? Connectivity().checkConnectivity;

  final http.Client _client;
  final Future<List<ConnectivityResult>> Function() _connectivityCheck;

  @override
  Future<OpenLibrarySearchResult> search(
    String title, {
    String author = '',
  }) async {
    if (title.trim().isEmpty) {
      throw AppError(
        'Informe um título para pesquisar.',
        type: AppErrorType.validation,
      );
    }

    final uri = Uri.https(
      Uri.parse(AppConstants.openLibraryBaseUrl).host,
      '/search.json',
      {
        'title': title.trim(),
        if (author.trim().isNotEmpty) 'author': author.trim(),
        'limit': '20',
      },
    );

    try {
      final connectivity = await _connectivityCheck();
      if (connectivity.contains(ConnectivityResult.none)) {
        return await _fromCache(title, author);
      }

      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 12));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AppError(
          'A Open Library respondeu com erro HTTP ${response.statusCode}.',
          type: AppErrorType.network,
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> ||
          decoded['docs'] is! List ||
          !List.from(decoded['docs']).every((item) => item is Map)) {
        throw AppError(
          'Resposta inválida da Open Library.',
          type: AppErrorType.network,
        );
      }

      final books = (decoded['docs'] as List)
          .cast<Map>()
          .map(
            (item) =>
                BookModel.fromOpenLibrary(Map<String, dynamic>.from(item)),
          )
          .toList();
      await _saveCache(title, author, books);
      return OpenLibrarySearchResult(books, fromCache: false);
    } on SocketException {
      return await _fromCache(title, author);
    } on TimeoutException {
      return await _fromCache(title, author);
    } on http.ClientException {
      return await _fromCache(title, author);
    } on AppError {
      rethrow;
    } on FormatException {
      throw AppError(
        'A Open Library retornou dados inválidos.',
        type: AppErrorType.network,
      );
    } catch (_) {
      throw AppError(
        'Não foi possível consultar a Open Library. Tente novamente.',
        type: AppErrorType.network,
      );
    }
  }

  Future<OpenLibrarySearchResult> _fromCache(
    String title,
    String author,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.searchCacheKey);
    if (raw == null) {
      throw AppError(
        'Sem conexão e nenhum resultado salvo em cache.',
        type: AppErrorType.network,
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      throw AppError('O cache está inválido.', type: AppErrorType.unknown);
    }
    if (decoded is! Map<String, dynamic>) {
      throw AppError('O cache está inválido.', type: AppErrorType.unknown);
    }

    final key = _cacheKey(title, author);
    final entry = decoded[key];
    if (entry is! List) {
      throw AppError(
        'Sem resultados recentes para esta pesquisa.',
        type: AppErrorType.network,
      );
    }
    final books = entry
        .whereType<Map>()
        .map((item) => BookModel.fromMap(Map<String, dynamic>.from(item)))
        .toList();
    return OpenLibrarySearchResult(books, fromCache: true);
  }

  Future<void> _saveCache(
    String title,
    String author,
    List<BookModel> books,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.searchCacheKey);
    final data = raw == null
        ? <String, dynamic>{}
        : Map<String, dynamic>.from(jsonDecode(raw) as Map);
    final key = _cacheKey(title, author);
    data.remove(key);
    data[key] = books.map((book) => book.toJson()).toList();
    while (data.length > 20) {
      data.remove(data.keys.first);
    }
    await prefs.setString(AppConstants.searchCacheKey, jsonEncode(data));
  }

  String _cacheKey(String title, String author) =>
      '${title.trim().toLowerCase()}|${author.trim().toLowerCase()}';
}

class OpenLibrarySearchResult {
  OpenLibrarySearchResult(this.books, {required this.fromCache});
  final List<BookModel> books;
  final bool fromCache;
}
