import 'package:get/get.dart';

import 'package:pave/data/repositories/preferences/reading_preferences_repository.dart';
import 'package:pave/data/repositories/profile/local_profile_repository.dart';
import 'package:pave/data/repositories/saved_books/saved_books_repository.dart';
import 'package:pave/ui/profile/controllers/profile_controller.dart';

class ProfileBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => ProfileController(
        saved: Get.find<SavedBooksRepository>(),
        prefs: Get.find<ReadingPreferencesRepository>(),
        local: Get.find<LocalProfileRepository>(),
      ),
    );
  }
}
