import 'package:flutter/foundation.dart';

import 'package:pave/data/models/books/book_model.dart';

/// A locally-saved book with the time it was saved (for ordering).
@immutable
class SavedBookModel {
  const SavedBookModel({required this.book, required this.savedAtMillis});

  final BookModel book;
  final int savedAtMillis;

  factory SavedBookModel.fromJson(Map<String, dynamic> json) => SavedBookModel(
        book: BookModel.fromJson(json['book'] as Map<String, dynamic>),
        savedAtMillis: json['savedAtMillis'] as int,
      );

  Map<String, dynamic> toJson() => {
        'book': book.toJson(),
        'savedAtMillis': savedAtMillis,
      };
}
