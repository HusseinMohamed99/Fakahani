import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/features/search/domain/smart_search.dart';

/// Local persistence for recent searches (SharedPreferences via
/// the existing [CachingHelper]). Clearable by the customer.
class SearchHistoryStore {
  static const String _key = 'fakahani_recent_searches';

  Future<List<String>> load() async {
    if (!CachingHelper.isInitialized) return const [];
    return CachingHelper.getListString(_key);
  }

  Future<List<String>> record(String query) async {
    final next = addToSearchHistory(await load(), query);
    await CachingHelper.setData(_key, next);
    return next;
  }

  Future<List<String>> remove(String entry) async {
    final next = removeFromSearchHistory(await load(), entry);
    await CachingHelper.setData(_key, next);
    return next;
  }

  Future<void> clear() async {
    if (!CachingHelper.isInitialized) return;
    await CachingHelper.removeData(_key);
  }
}
