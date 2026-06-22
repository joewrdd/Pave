import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/data/models/chat/chat_message.dart';
import 'package:pave/data/repositories/chat/ai_chat_repository.dart';
import 'package:pave/data/repositories/saved_books/saved_books_repository.dart';
import 'package:pave/data/shared/controller/base_controller.dart';
import 'package:pave/routes/routes.dart';
import 'package:pave/ui/shared/widgets/pave_assistant_avatar.dart';
import 'package:pave/ui/shared/widgets/pave_auth_prompt.dart';

class ChatController extends BaseController {
  ChatController({
    required AiChatRepository chat,
    required SavedBooksRepository saved,
  })  : _chat = chat,
        _saved = saved;

  final AiChatRepository _chat;
  final SavedBooksRepository _saved;
  static const _uuid = Uuid();

  final RxList<ChatMessageModel> messages = <ChatMessageModel>[].obs;
  final TextEditingController inputController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final RxString draft = ''.obs;
  final Rx<PaveAvatarState> assistantState = PaveAvatarState.idle.obs;
  final RxBool isTyping = false.obs;
  final RxInt savedVersion = 0.obs;

  static const List<String> suggestedPrompts = [
    'Find me a dark fantasy book',
    'Something like Atomic Habits',
    'A short book about discipline',
    'I want a cozy fiction book',
    'What should I read after Dune?',
    'A calm, slow read',
  ];

  bool get isEmpty => messages.isEmpty;
  bool get canSend => draft.value.trim().isNotEmpty && !isTyping.value;

  @override
  void onInit() {
    super.onInit();
    messages.assignAll(_chat.history());
    assistantState.value =
        isEmpty ? PaveAvatarState.idle : PaveAvatarState.happy;
    inputController.addListener(() => draft.value = inputController.text);
    registerDisposer(inputController.dispose);
    registerDisposer(scrollController.dispose);

    // Deep-link: open chat pre-seeded with a prompt (quick paths from Home /
    // Discover / Search).
    final arg = Get.arguments;
    if (arg is Map && arg['prompt'] is String && messages.isEmpty) {
      final prompt = arg['prompt'] as String;
      Future<void>.microtask(() => sendMessage(prompt));
    }
  }

  Future<void> sendMessage([String? preset]) async {
    final text = (preset ?? inputController.text).trim();
    if (text.isEmpty || isTyping.value) return;
    inputController.clear();
    draft.value = '';
    messages.add(ChatMessageModel(
      id: _uuid.v4(),
      role: ChatMessageRole.user,
      text: text,
      createdAtMillis: DateTime.now().millisecondsSinceEpoch,
    ));
    _persist();
    await _generate(text);
  }

  void selectSuggestedPrompt(String prompt) => sendMessage(prompt);

  Future<void> retryLastMessage() async {
    final lastUser = _lastUserText();
    if (lastUser == null) return;
    if (messages.isNotEmpty && messages.last.isError) messages.removeLast();
    await _generate(lastUser);
  }

  Future<void> _generate(String text) async {
    isTyping.value = true;
    assistantState.value = PaveAvatarState.thinking;
    // Simulated "thinking" beat — non-blocking; the UI shows the typing dots.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    try {
      final reply = await _chat.reply(text);
      messages.add(ChatMessageModel(
        id: _uuid.v4(),
        role: ChatMessageRole.assistant,
        text: reply.text,
        recommendations: reply.recommendations,
        createdAtMillis: DateTime.now().millisecondsSinceEpoch,
      ));
      assistantState.value = reply.recommendations.isNotEmpty
          ? PaveAvatarState.recommending
          : PaveAvatarState.happy;
    } catch (_) {
      messages.add(ChatMessageModel(
        id: _uuid.v4(),
        role: ChatMessageRole.assistant,
        text: 'Something hiccuped reaching for those. Tap retry?',
        isError: true,
        createdAtMillis: DateTime.now().millisecondsSinceEpoch,
      ));
      assistantState.value = PaveAvatarState.error;
    } finally {
      isTyping.value = false;
      _persist();
    }
  }

  String? _lastUserText() {
    for (var i = messages.length - 1; i >= 0; i--) {
      if (messages[i].isUser) return messages[i].text;
    }
    return null;
  }

  bool isSaved(String bookId) => isLoggedIn && _saved.isSaved(bookId);

  Future<void> toggleSave(BookModel book) async {
    if (!isLoggedIn) {
      await PaveAuthPrompt.show();
      return;
    }
    await _saved.toggle(book);
    savedVersion.value++;
  }

  void openBookDetails(BookModel book) =>
      Get.toNamed<dynamic>(CustomRoutes.bookDetails, arguments: book);

  Future<void> clearConversation() async {
    messages.clear();
    assistantState.value = PaveAvatarState.idle;
    await _chat.clearHistory();
  }

  void _persist() => _chat.saveHistory(messages.toList());

  @override
  void onClose() {
    messages.close();
    draft.close();
    assistantState.close();
    isTyping.close();
    savedVersion.close();
    super.onClose();
  }
}
