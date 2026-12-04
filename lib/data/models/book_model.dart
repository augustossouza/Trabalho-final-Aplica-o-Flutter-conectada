import 'package:cloud_firestore/cloud_firestore.dart';

class BookModel {
  BookModel({
    this.id = '',
    required this.title,
    this.author = '',
    this.year,
    this.coverUrl,
    this.status = ReadingStatus.notStarted,
    this.notes = '',
    this.localImagePath,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String title;
  final String author;
  final int? year;
  final String? coverUrl;
  final ReadingStatus status;
  final String notes;
  final String? localImagePath;
  final DateTime updatedAt;

  factory BookModel.fromOpenLibrary(Map<String, dynamic> json) {
    final authors = json['author_name'];
    final author = authors is List
        ? authors.whereType<String>().join(', ')
        : (json['author']?.toString() ?? '');
    final coverId = json['cover_i'];
    final rawYear = json['first_publish_year'];
    return BookModel(
      id: json['key']?.toString().split('/').last ?? '',
      title: json['title'] is String && (json['title'] as String).isNotEmpty
          ? json['title'] as String
          : 'Título indisponível',
      author: author,
      year: rawYear is int ? rawYear : int.tryParse(rawYear?.toString() ?? ''),
      coverUrl: coverId is int
          ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
          : null,
    );
  }

  factory BookModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final yearValue = map['year'];
    final rawImagePath = map['localImagePath'];
    return BookModel(
      id: id,
      title: map['title']?.toString() ?? '',
      author: map['author']?.toString() ?? '',
      year: yearValue is int ? yearValue : int.tryParse('$yearValue'),
      coverUrl: map['coverUrl']?.toString(),
      status: ReadingStatus.fromString(map['status']?.toString()),
      notes: map['notes']?.toString() ?? '',
      localImagePath: rawImagePath is String ? rawImagePath : null,
      updatedAt: _parseDate(map['updatedAt']),
    );
  }

  static DateTime _parseDate(Object? value) {
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw const FormatException('Book updatedAt is missing or invalid.');
  }

  Map<String, dynamic> toFirestoreMap() => {
    'title': title,
    'author': author,
    'year': year,
    'coverUrl': coverUrl,
    'status': status.name,
    'notes': notes,
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  Map<String, dynamic> toJson() => {
    'title': title,
    'author': author,
    'year': year,
    'coverUrl': coverUrl,
    'status': status.name,
    'notes': notes,
    'localImagePath': localImagePath,
    'updatedAt': updatedAt.toIso8601String(),
  };

  BookModel copyWith({
    String? id,
    String? title,
    String? author,
    int? year,
    String? coverUrl,
    ReadingStatus? status,
    String? notes,
    String? localImagePath,
    DateTime? updatedAt,
  }) => BookModel(
    id: id ?? this.id,
    title: title ?? this.title,
    author: author ?? this.author,
    year: year ?? this.year,
    coverUrl: coverUrl ?? this.coverUrl,
    status: status ?? this.status,
    notes: notes ?? this.notes,
    localImagePath: localImagePath ?? this.localImagePath,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

enum ReadingStatus {
  notStarted,
  reading,
  finished;

  static ReadingStatus fromString(String? value) {
    return ReadingStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => ReadingStatus.notStarted,
    );
  }

  String get label {
    switch (this) {
      case ReadingStatus.notStarted:
        return 'Não iniciado';
      case ReadingStatus.reading:
        return 'Lendo';
      case ReadingStatus.finished:
        return 'Concluído';
    }
  }
}
