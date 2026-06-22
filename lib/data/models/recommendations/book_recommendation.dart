import 'package:flutter/foundation.dart';

import 'package:pave/data/models/books/book_model.dart';

/// A recommended book plus the local AI's short reason for suggesting it.
@immutable
class BookRecommendationModel {
  const BookRecommendationModel({
    required this.book,
    required this.reason,
    this.matchedMoodId,
  });

  final BookModel book;
  final String reason;
  final String? matchedMoodId;

  factory BookRecommendationModel.fromJson(Map<String, dynamic> json) =>
      BookRecommendationModel(
        book: BookModel.fromJson(json['book'] as Map<String, dynamic>),
        reason: json['reason'] as String,
        matchedMoodId: json['matchedMoodId'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'book': book.toJson(),
        'reason': reason,
        'matchedMoodId': matchedMoodId,
      };
}
