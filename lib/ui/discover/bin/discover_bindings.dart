import 'package:get/get.dart';

import 'package:pave/data/repositories/books/i_books_repository.dart';
import 'package:pave/data/repositories/saved_books/saved_books_repository.dart';
import 'package:pave/ui/discover/controllers/discover_controller.dart';

class DiscoverBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => DiscoverController(
        books: Get.find<IBooksRepository>(),
        saved: Get.find<SavedBooksRepository>(),
      ),
    );
  }
}
