import 'package:pave/data/models/preferences/recent_search.dart';
import 'package:pave/utils/local_storage/storage.dart';

/// Local-only recent searches (deduped, capped, newest first).
class RecentSearchesRepository {
  RecentSearchesRepository(this._storage);

  final LocalStorage _storage;
  static const _key = 'recent_searches';
  static const _max = 12;

  List<RecentSearchModel> all() {
    final raw = _storage.readData<dynamic>(_key);
    if (raw is! List) return const [];
    final items = raw
        .whereType<Map<dynamic, dynamic>>()
        .map((m) => RecentSearchModel.fromJson(Map<String, dynamic>.from(m)))
        .toList()
      ..sort((a, b) => b.atMillis.compareTo(a.atMillis));
    return items;
  }

  List<String> queries() => all().map((r) => r.query).toList();

  Future<void> add(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    final items = all()
      ..removeWhere((r) => r.query.toLowerCase() == q.toLowerCase());
    items.insert(
      0,
      RecentSearchModel(query: q, atMillis: DateTime.now().millisecondsSinceEpoch),
    );
    final capped = items.take(_max).toList();
    await _storage.saveData(_key, capped.map((r) => r.toJson()).toList());
  }

  Future<void> remove(String query) async {
    final items = all()
      ..removeWhere((r) => r.query.toLowerCase() == query.toLowerCase());
    await _storage.saveData(_key, items.map((r) => r.toJson()).toList());
  }

  Future<void> clear() => _storage.removeData(_key);
}
