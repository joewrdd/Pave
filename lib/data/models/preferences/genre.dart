import 'package:flutter/foundation.dart';

/// A book genre, backed by an Open Library subject slug for fetching.
@immutable
class GenreModel {
  const GenreModel({
    required this.id,
    required this.label,
    required this.subject,
    this.keywords = const [],
  });

  final String id;
  final String label;

  /// Open Library subject slug, e.g. `fantasy`, `self-help`.
  final String subject;
  final List<String> keywords;

  factory GenreModel.fromJson(Map<String, dynamic> json) => GenreModel(
        id: json['id'] as String,
        label: json['label'] as String,
        subject: json['subject'] as String,
        keywords:
            (json['keywords'] as List?)?.whereType<String>().toList() ?? const [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'subject': subject,
        'keywords': keywords,
      };
}
