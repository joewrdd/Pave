import 'package:flutter/foundation.dart';

/// Local-only reading preferences that personalize recommendations.
@immutable
class UserReadingPreferenceModel {
  const UserReadingPreferenceModel({
    this.favoriteGenreIds = const [],
    this.favoriteMoodIds = const [],
    this.readingGoal,
    this.maxBudget,
  });

  final List<String> favoriteGenreIds;
  final List<String> favoriteMoodIds;

  /// Free-form goal, e.g. "read more", "focus", "learn something new".
  final String? readingGoal;

  /// Optional budget ceiling (local only; Open Library has no price).
  final double? maxBudget;

  static const empty = UserReadingPreferenceModel();

  bool get isPersonalized =>
      favoriteGenreIds.isNotEmpty ||
      favoriteMoodIds.isNotEmpty ||
      readingGoal != null;

  UserReadingPreferenceModel copyWith({
    List<String>? favoriteGenreIds,
    List<String>? favoriteMoodIds,
    String? readingGoal,
    double? maxBudget,
  }) =>
      UserReadingPreferenceModel(
        favoriteGenreIds: favoriteGenreIds ?? this.favoriteGenreIds,
        favoriteMoodIds: favoriteMoodIds ?? this.favoriteMoodIds,
        readingGoal: readingGoal ?? this.readingGoal,
        maxBudget: maxBudget ?? this.maxBudget,
      );

  factory UserReadingPreferenceModel.fromJson(Map<String, dynamic> json) =>
      UserReadingPreferenceModel(
        favoriteGenreIds:
            (json['favoriteGenreIds'] as List?)?.whereType<String>().toList() ??
                const [],
        favoriteMoodIds:
            (json['favoriteMoodIds'] as List?)?.whereType<String>().toList() ??
                const [],
        readingGoal: json['readingGoal'] as String?,
        maxBudget: (json['maxBudget'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'favoriteGenreIds': favoriteGenreIds,
        'favoriteMoodIds': favoriteMoodIds,
        'readingGoal': readingGoal,
        'maxBudget': maxBudget,
      };
}
