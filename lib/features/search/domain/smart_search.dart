import 'package:fakahani/core/entities/catalog_category.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/logic/search_normalization/search_normalization.dart';

/// Stage 1 smart-search pure logic: live suggestions from the
/// real catalogue, popular searches from real categories /
/// featured products, and recent-search history list rules.
/// Arabic-normalized via [normalizeSearchText]; nothing is
/// invented — every suggestion is a stored product/category.

class SearchSuggestion {
  const SearchSuggestion({
    required this.label,
    required this.query,
    required this.isCategory,
  });
  final String label;
  final String query;
  final bool isCategory;
}

/// Live suggestions for [rawQuery]: prefix matches first, then
/// contains matches; categories before products within a rank.
/// Empty query returns no suggestions (history/popular show).
List<SearchSuggestion> searchSuggestions({
  required List<ProductEntity> products,
  required List<CatalogCategory> categories,
  required String rawQuery,
  required bool isArabic,
  int limit = 8,
}) {
  final query = normalizeSearchText(rawQuery);
  if (query.isEmpty) return const [];
  final ranked = <(int, int, SearchSuggestion)>[];
  final seen = <String>{};

  void consider(
    String label,
    bool isCategory,
    int order, {
    String? matchLabel,
  }) {
    final normalized = normalizeSearchText(matchLabel ?? label);
    if (normalized.isEmpty) return;
    final int? rank = normalized.startsWith(query)
        ? 0
        : normalized.contains(query)
        ? 1
        : null;
    if (rank == null || !seen.add(normalizeSearchText(label))) return;
    ranked.add((
      rank,
      order,
      SearchSuggestion(label: label, query: label, isCategory: isCategory),
    ));
  }

  var order = 0;
  for (final category in categories) {
    consider(category.label(isArabic ? 'ar' : 'en'), true, order++);
    // Match the other language too, display stays localized.
    final other = category.label(isArabic ? 'en' : 'ar');
    if (normalizeSearchText(other).contains(query)) {
      consider(
        category.label(isArabic ? 'ar' : 'en'),
        true,
        order++,
        matchLabel: other,
      );
    }
  }
  for (final product in products) {
    if (!product.isActive) continue;
    consider(product.nameFor(isArabic: isArabic), false, order++);
    final other = product.nameFor(isArabic: !isArabic);
    if (normalizeSearchText(other).contains(query)) {
      consider(
        product.nameFor(isArabic: isArabic),
        false,
        order++,
        matchLabel: other,
      );
    }
  }
  ranked.sort((a, b) {
    final byRank = a.$1.compareTo(b.$1);
    return byRank != 0 ? byRank : a.$2.compareTo(b.$2);
  });
  return ranked.take(limit).map((e) => e.$3).toList();
}

/// Popular searches: real category names first, then featured /
/// best-rated product names. Deduped, capped.
List<String> popularSearches({
  required List<ProductEntity> products,
  required List<CatalogCategory> categories,
  required bool isArabic,
  int limit = 10,
}) {
  final result = <String>[];
  final seen = <String>{};
  void add(String label) {
    final key = normalizeSearchText(label);
    if (key.isEmpty || !seen.add(key)) return;
    if (result.length < limit) result.add(label);
  }

  for (final category in categories) {
    add(category.label(isArabic ? 'ar' : 'en'));
  }
  final featured =
      products.where((p) => p.isActive && p.isFeaturedItem).toList()
        ..sort((a, b) => b.avgRating.compareTo(a.avgRating));
  for (final product in featured) {
    add(product.nameFor(isArabic: isArabic));
  }
  if (result.isEmpty) {
    for (final product in products.where((p) => p.isActive)) {
      add(product.nameFor(isArabic: isArabic));
    }
  }
  return result;
}

/// Recent-search history rules: newest first, deduped by
/// normalized text, capped at [maxSearchHistory].
const int maxSearchHistory = 10;

List<String> addToSearchHistory(List<String> history, String rawQuery) {
  final query = rawQuery.trim();
  if (query.isEmpty) return List.of(history);
  final key = normalizeSearchText(query);
  final next = <String>[
    query,
    ...history.where((h) => normalizeSearchText(h) != key),
  ];
  return next.take(maxSearchHistory).toList();
}

List<String> removeFromSearchHistory(List<String> history, String entry) {
  final key = normalizeSearchText(entry);
  return history.where((h) => normalizeSearchText(h) != key).toList();
}
