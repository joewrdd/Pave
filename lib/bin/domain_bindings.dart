import 'package:get/get.dart';

import 'package:pave/data/core/http_service.dart';
import 'package:pave/data/repositories/books/i_books_repository.dart';
import 'package:pave/data/repositories/books/public_books_repository.dart';
import 'package:pave/data/repositories/chat/ai_chat_repository.dart';
import 'package:pave/data/repositories/preferences/reading_preferences_repository.dart';
import 'package:pave/data/repositories/preferences/recent_searches_repository.dart';
import 'package:pave/data/repositories/profile/local_profile_repository.dart';
import 'package:pave/data/repositories/recommendations/recommendations_repository.dart';
import 'package:pave/data/repositories/saved_books/saved_books_repository.dart';
import 'package:pave/infra/cache/local_cache_service.dart';
import 'package:pave/utils/local_storage/storage.dart';

/// Domain (app-specific) DI registration — the Pave product extension point.
///
/// Public book data comes from Open Library via [PublicBooksRepository]; all
/// user-specific data is LOCAL-only ([LocalStorage]/[ILocalCacheService]).
/// Registered permanent (singletons) and resolved in dependency order.
class DomainBindings extends Bindings {
  @override
  void dependencies() {
    final storage = Get.find<LocalStorage>();

    // Public catalog (Open Library) — no auth, network result cache.
    Get.put<IBooksRepository>(
      PublicBooksRepository(
        httpService: Get.find<HttpService>(),
        cache: Get.find<ILocalCacheService>(),
      ),
      permanent: true,
    );

    // Local user-data repositories.
    Get.put<SavedBooksRepository>(SavedBooksRepository(storage), permanent: true);
    Get.put<ReadingPreferencesRepository>(
      ReadingPreferencesRepository(storage),
      permanent: true,
    );
    Get.put<RecentSearchesRepository>(
      RecentSearchesRepository(storage),
      permanent: true,
    );
    Get.put<LocalProfileRepository>(
      LocalProfileRepository(storage),
      permanent: true,
    );

    // Local AI: recommender (needs books + prefs), then chat (needs recommender).
    Get.put<RecommendationsRepository>(
      RecommendationsRepository(
        books: Get.find<IBooksRepository>(),
        prefs: Get.find<ReadingPreferencesRepository>(),
      ),
      permanent: true,
    );
    Get.put<AiChatRepository>(
      AiChatRepository(
        recommender: Get.find<RecommendationsRepository>(),
        storage: storage,
      ),
      permanent: true,
    );
  }
}
