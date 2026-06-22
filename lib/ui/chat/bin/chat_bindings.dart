import 'package:get/get.dart';

import 'package:pave/data/repositories/chat/ai_chat_repository.dart';
import 'package:pave/data/repositories/saved_books/saved_books_repository.dart';
import 'package:pave/ui/chat/controllers/chat_controller.dart';

class ChatBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => ChatController(
        chat: Get.find<AiChatRepository>(),
        saved: Get.find<SavedBooksRepository>(),
      ),
    );
  }
}
