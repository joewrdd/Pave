import 'package:flutter/painting.dart' show Color;

import 'package:pave/data/models/preferences/mood.dart';
import 'package:pave/utils/theme/extensions/tokens/app_gradients.dart';

/// Curated reading moods. Hues come from the bloom palette (the one place color
/// is allowed) so mood chips/collections can tint without leaving the system.
const List<MoodModel> kSeedMoods = [
  MoodModel(
    id: 'cozy',
    label: 'Cozy',
    seed: Color(0xFFFFB347),
    keywords: ['cozy', 'comfort', 'warm', 'gentle', 'wholesome', 'feel good'],
    subjects: ['cozy', 'fiction'],
  ),
  MoodModel(
    id: 'dark',
    label: 'Dark',
    seed: AppGradients.bloomViolet,
    keywords: ['dark', 'grim', 'gritty', 'morally grey', 'bleak'],
    subjects: ['dark_fantasy', 'horror'],
  ),
  MoodModel(
    id: 'focus',
    label: 'Focus',
    seed: AppGradients.bloomLime,
    keywords: ['focus', 'discipline', 'productivity', 'deep work', 'habits'],
    subjects: ['self-help', 'success'],
  ),
  MoodModel(
    id: 'calm',
    label: 'Calm',
    seed: AppGradients.bloomTeal,
    keywords: ['calm', 'relax', 'peaceful', 'soothing', 'slow', 'quiet'],
    subjects: ['mindfulness', 'nature'],
  ),
  MoodModel(
    id: 'adventurous',
    label: 'Adventurous',
    seed: AppGradients.bloomCyan,
    keywords: ['adventure', 'epic', 'quest', 'bold', 'exciting'],
    subjects: ['adventure', 'fantasy'],
  ),
  MoodModel(
    id: 'romantic',
    label: 'Romantic',
    seed: AppGradients.bloomMagenta,
    keywords: ['romance', 'love', 'swoony', 'heartfelt', 'tender'],
    subjects: ['romance', 'love'],
  ),
  MoodModel(
    id: 'curious',
    label: 'Curious',
    seed: Color(0xFFFAFF69),
    keywords: ['curious', 'learn', 'ideas', 'big ideas', 'why', 'how'],
    subjects: ['science', 'psychology'],
  ),
  MoodModel(
    id: 'reflective',
    label: 'Reflective',
    seed: Color(0xFF8AB0FF),
    keywords: ['reflective', 'thoughtful', 'melancholy', 'wistful', 'deep'],
    subjects: ['philosophy', 'literary_fiction'],
  ),
];

MoodModel? seedMoodById(String id) {
  for (final m in kSeedMoods) {
    if (m.id == id) return m;
  }
  return null;
}
