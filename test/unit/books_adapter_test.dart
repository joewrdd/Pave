import 'package:flutter_test/flutter_test.dart';

import 'package:pave/data/core/http_service.dart';
import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/data/repositories/books/public_books_repository.dart';

void main() {
  group('Open Library → BookModel adapter', () {
    test('maps a search doc', () {
      final book = BookModel.fromOpenLibraryDoc(const {
        'key': '/works/OL45804W',
        'title': 'Fantastic Mr Fox',
        'author_name': ['Roald Dahl'],
        'cover_i': 6498519,
        'first_publish_year': 1970,
        'ratings_average': 4.1,
        'ratings_count': 23,
        'subject': ['Foxes', 'Juvenile fiction'],
      });

      expect(book.id, '/works/OL45804W');
      expect(book.title, 'Fantastic Mr Fox');
      expect(book.authors, ['Roald Dahl']);
      expect(book.coverUrl, 'https://covers.openlibrary.org/b/id/6498519-L.jpg');
      expect(book.thumbnailUrl, contains('6498519-M.jpg'));
      expect(book.publishedDate, '1970');
      expect(book.averageRating, 4.1);
      expect(book.categories, contains('Foxes'));
      expect(book.infoLink, 'https://openlibrary.org/works/OL45804W');
    });

    test('maps a subject work (cover_id + authors[].name)', () {
      final book = BookModel.fromOpenLibraryDoc(const {
        'key': '/works/OL138052W',
        'title': "Alice's Adventures in Wonderland",
        'authors': [
          {'name': 'Lewis Carroll'}
        ],
        'cover_id': 10527843,
      });
      expect(book.authors, ['Lewis Carroll']);
      expect(book.coverUrl, contains('10527843-L.jpg'));
    });

    test('merges a work-details document', () {
      final base = BookModel.fromOpenLibraryDoc(const {
        'key': '/works/OL1W',
        'title': 'Dune',
      });
      final merged = base.mergeOpenLibraryWork(const {
        'description': {'value': 'A desert-planet epic.'},
        'subjects': ['Science fiction', 'Space opera'],
      });
      expect(merged.description, 'A desert-planet epic.');
      expect(merged.categories, contains('Science fiction'));
    });

    test('round-trips through local JSON', () {
      const book = BookModel(
        id: 'seed:dune',
        title: 'Dune',
        authors: ['Frank Herbert'],
        price: 9.99,
        currencyCode: 'USD',
        source: 'seed',
      );
      final restored = BookModel.fromJson(book.toJson());
      expect(restored.id, book.id);
      expect(restored.price, 9.99);
      expect(restored.source, 'seed');
    });
  });

  // Live network round-trip. The Dart test VM has no network in this sandbox,
  // so it's skipped here; verified live on-device. Flip `skip` to run locally.
  test('live Open Library search returns mapped books', () async {
    final repo = PublicBooksRepository(httpService: HttpService());
    final books = await repo.search('atomic habits', limit: 3);
    expect(books, isNotEmpty);
    expect(books.first.title, isNotEmpty);
  }, skip: 'requires network; verified on-device', timeout: const Timeout(Duration(seconds: 30)));
}
