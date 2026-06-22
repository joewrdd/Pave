import 'package:pave/data/models/chat/chat_message.dart';
import 'package:pave/data/models/recommendations/book_recommendation.dart';
import 'package:pave/data/repositories/recommendations/recommendations_repository.dart';
import 'package:pave/utils/local_storage/storage.dart';

/// A generated assistant reply: friendly text + rich recommendation cards.
class AiReply {
  const AiReply({required this.text, required this.recommendations});
  final String text;
  final List<BookRecommendationModel> recommendations;
}

/// Local mock AI. Generates a warm, concise reply + 2–5 book recommendation
/// cards using the local [RecommendationsRepository]. No external AI API; chat
/// history is local-only. The typing delay is simulated by the controller.
class AiChatRepository {
  AiChatRepository({
    required RecommendationsRepository recommender,
    required LocalStorage storage,
  })  : _recommender = recommender,
        _storage = storage;

  final RecommendationsRepository _recommender;
  final LocalStorage _storage;
  static const _historyKey = 'chat_history';

  static const _openers = [
    "I'd start with these. They match what you're after, without the filler.",
    "Here's what I'd reach for. A few angles to choose from.",
    "Got it. These line up nicely with that ask.",
    "Good one. I think you'll like these.",
  ];

  Future<AiReply> reply(String userMessage) async {
    final recs = await _recommender.recommend(userMessage, max: 4);
    if (recs.isEmpty) {
      return const AiReply(
        text:
            "I couldn't pin down a great match for that. Want to try a mood, a genre, or a book you already love?",
        recommendations: [],
      );
    }
    final opener = _openers[userMessage.length % _openers.length];
    return AiReply(text: opener, recommendations: recs);
  }

  // ── local history ────────────────────────────────────────────────────
  List<ChatMessageModel> history() {
    final raw = _storage.readData<dynamic>(_historyKey);
    if (raw is! List) return const [];
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map((m) => ChatMessageModel.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  Future<void> saveHistory(List<ChatMessageModel> messages) =>
      _storage.saveData(_historyKey, messages.map((m) => m.toJson()).toList());

  Future<void> clearHistory() => _storage.removeData(_historyKey);
}
