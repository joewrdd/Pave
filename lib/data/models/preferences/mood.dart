import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;

/// A reading mood. The [seed] hue is the one place color is encoded (per the
/// "bloom" decision) — it tints mood chips and collection blooms. [keywords]
/// feed the local recommender's intent matching.
@immutable
class MoodModel {
  const MoodModel({
    required this.id,
    required this.label,
    required this.seed,
    this.keywords = const [],
    this.subjects = const [],
  });

  final String id;
  final String label;
  final Color seed;

  /// Phrases that map free text to this mood (e.g. "calm", "relax", "gentle").
  final List<String> keywords;

  /// Open Library subjects this mood pulls candidates from.
  final List<String> subjects;

  factory MoodModel.fromJson(Map<String, dynamic> json) => MoodModel(
        id: json['id'] as String,
        label: json['label'] as String,
        seed: Color(json['seed'] as int),
        keywords:
            (json['keywords'] as List?)?.whereType<String>().toList() ?? const [],
        subjects:
            (json['subjects'] as List?)?.whereType<String>().toList() ?? const [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'seed': seed.toARGB32(),
        'keywords': keywords,
        'subjects': subjects,
      };
}
