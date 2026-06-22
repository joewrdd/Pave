import 'package:get/get.dart';

import 'package:pave/data/repositories/books/i_books_repository.dart';
import 'package:pave/data/repositories/preferences/recent_searches_repository.dart';
import 'package:pave/data/repositories/saved_books/saved_books_repository.dart';
import 'package:pave/ui/search/controllers/search_controller.dart';

class SearchBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => BookSearchController(
        books: Get.find<IBooksRepository>(),
        recent: Get.find<RecentSearchesRepository>(),
        saved: Get.find<SavedBooksRepository>(),
      ),
    );
  }
}
