import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/data/models/books/saved_book.dart';
import 'package:pave/utils/local_storage/storage.dart';

/// Local-only saved books. Stored as a single JSON list under one key (no need
/// to enumerate cache keys). Newest first.
class SavedBooksRepository {
  SavedBooksRepository(this._storage);

  final LocalStorage _storage;
  static const _key = 'saved_books';

  List<SavedBookModel> all() {
    final raw = _storage.readData<dynamic>(_key);
    if (raw is! List) return const [];
    final items = raw
        .whereType<Map<dynamic, dynamic>>()
        .map((m) => SavedBookModel.fromJson(Map<String, dynamic>.from(m)))
        .toList()
      ..sort((a, b) => b.savedAtMillis.compareTo(a.savedAtMillis));
    return items;
  }

  List<BookModel> savedBooks() => all().map((s) => s.book).toList();

  int get count => all().length;

  bool isSaved(String bookId) => all().any((s) => s.book.id == bookId);

  /// Toggles saved state; returns the NEW saved state (true = now saved).
  Future<bool> toggle(BookModel book) async {
    final items = all();
    final idx = items.indexWhere((s) => s.book.id == book.id);
    final bool nowSaved;
    if (idx >= 0) {
      items.removeAt(idx);
      nowSaved = false;
    } else {
      items.add(SavedBookModel(
        book: book,
        savedAtMillis: DateTime.now().millisecondsSinceEpoch,
      ));
      nowSaved = true;
    }
    await _persist(items);
    return nowSaved;
  }

  Future<void> remove(String bookId) async {
    final items = all()..removeWhere((s) => s.book.id == bookId);
    await _persist(items);
  }

  Future<void> _persist(List<SavedBookModel> items) =>
      _storage.saveData(_key, items.map((s) => s.toJson()).toList());
}
