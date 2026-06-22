import 'package:pave/data/models/books/book_model.dart';

/// Public book catalog (Open Library). Read-only, no auth, no user data.
abstract class IBooksRepository {
  Future<List<BookModel>> search(String query, {int limit, int offset});
  Future<List<BookModel>> trending({int limit});
  Future<List<BookModel>> bySubject(String subject, {int limit});

  /// Enriches a lean book with description / ratings / page-count.
  Future<BookModel> details(BookModel book);

  /// Books similar to [book] (by subject/author).
  Future<List<BookModel>> similar(BookModel book, {int limit});

  /// Best-effort cover lookup for a title with no cover (seed books).
  Future<String?> coverForTitle(String title, {String? author});
}
