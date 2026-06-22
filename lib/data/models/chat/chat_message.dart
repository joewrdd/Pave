import 'package:flutter/foundation.dart';

import 'package:pave/data/models/recommendations/book_recommendation.dart';

enum ChatMessageRole { user, assistant }

/// One message in the AI chat. Assistant messages may carry rich book
/// recommendation cards. All local — never sent anywhere.
@immutable
class ChatMessageModel {
  const ChatMessageModel({
    required this.id,
    required this.role,
    required this.text,
    this.recommendations = const [],
    required this.createdAtMillis,
    this.isError = false,
  });

  final String id;
  final ChatMessageRole role;
  final String text;
  final List<BookRecommendationModel> recommendations;
  final int createdAtMillis;
  final bool isError;

  bool get isUser => role == ChatMessageRole.user;
  bool get hasRecommendations => recommendations.isNotEmpty;

  ChatMessageModel copyWith({
    String? text,
    List<BookRecommendationModel>? recommendations,
    bool? isError,
  }) =>
      ChatMessageModel(
        id: id,
        role: role,
        text: text ?? this.text,
        recommendations: recommendations ?? this.recommendations,
        createdAtMillis: createdAtMillis,
        isError: isError ?? this.isError,
      );

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) =>
      ChatMessageModel(
        id: json['id'] as String,
        role: ChatMessageRole.values.byName(json['role'] as String),
        text: json['text'] as String,
        recommendations: (json['recommendations'] as List?)
                ?.whereType<Map<String, dynamic>>()
                .map(BookRecommendationModel.fromJson)
                .toList() ??
            const [],
        createdAtMillis: json['createdAtMillis'] as int,
        isError: (json['isError'] as bool?) ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role.name,
        'text': text,
        'recommendations': recommendations.map((r) => r.toJson()).toList(),
        'createdAtMillis': createdAtMillis,
        'isError': isError,
      };
}
