import 'package:flutter/foundation.dart';

/// A locally-stored recent search query.
@immutable
class RecentSearchModel {
  const RecentSearchModel({required this.query, required this.atMillis});

  final String query;
  final int atMillis;

  factory RecentSearchModel.fromJson(Map<String, dynamic> json) =>
      RecentSearchModel(
        query: json['query'] as String,
        atMillis: json['atMillis'] as int,
      );

  Map<String, dynamic> toJson() => {'query': query, 'atMillis': atMillis};
}
