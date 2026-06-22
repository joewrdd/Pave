import 'package:get/get.dart';

import 'package:pave/data/repositories/books/i_books_repository.dart';
import 'package:pave/data/repositories/recommendations/recommendations_repository.dart';
import 'package:pave/data/repositories/saved_books/saved_books_repository.dart';
import 'package:pave/data/shared/session/user_session_manager.dart';
import 'package:pave/ui/home/controllers/home_controller.dart';

class HomeBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => HomeController(
        recommender: Get.find<RecommendationsRepository>(),
        books: Get.find<IBooksRepository>(),
        saved: Get.find<SavedBooksRepository>(),
        session: Get.find<UserSessionManager>(),
      ),
    );
  }
}
