import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/logic/search_normalization/search_normalization.dart';

/// Storefront grouping derived only from fields the backend
/// actually sends. There is no category field on
/// [ProductEntity], so the chips are honest data slices:
/// everything, featured, organic, and top rated.
enum ProductCategory { all, featured, organic, topRated }

/// Sort orders offered on search / listing screens.
/// [relevance] keeps the order the backend returned.
enum ProductSort { relevance, priceAsc, priceDesc, rating, nameAsc }

/// Minimum average rating for the top-rated slice.
const double kTopRatedMinRating = 4;

/// Immutable filter + sort criteria. Pure value object so the
/// filtering below can be unit tested without any widget.
class ProductFilterCriteria {
  const ProductFilterCriteria({
    this.query = '',
    this.category = ProductCategory.all,
    this.minPrice,
    this.maxPrice,
    this.minRating = 0,
    this.onlyOrganic = false,
    this.onlyFeatured = false,
    this.sort = ProductSort.relevance,
  });

  final String query;
  final ProductCategory category;
  final num? minPrice;
  final num? maxPrice;
  final double minRating;
  final bool onlyOrganic;
  final bool onlyFeatured;
  final ProductSort sort;

  bool get hasActiveFilters =>
      category != ProductCategory.all ||
      minPrice != null ||
      maxPrice != null ||
      minRating > 0 ||
      onlyOrganic ||
      onlyFeatured;

  ProductFilterCriteria copyWith({
    String? query,
    ProductCategory? category,
    num? minPrice,
    num? maxPrice,
    double? minRating,
    bool? onlyOrganic,
    bool? onlyFeatured,
    ProductSort? sort,
    bool clearPriceRange = false,
  }) {
    return ProductFilterCriteria(
      query: query ?? this.query,
      category: category ?? this.category,
      minPrice: clearPriceRange ? null : (minPrice ?? this.minPrice),
      maxPrice: clearPriceRange ? null : (maxPrice ?? this.maxPrice),
      minRating: minRating ?? this.minRating,
      onlyOrganic: onlyOrganic ?? this.onlyOrganic,
      onlyFeatured: onlyFeatured ?? this.onlyFeatured,
      sort: sort ?? this.sort,
    );
  }

  /// Same sort/query, every filter back to its default.
  ProductFilterCriteria clearedFilters() {
    return ProductFilterCriteria(query: query, sort: sort);
  }
}

/// Whether [product] belongs to [category].
bool productInCategory(ProductEntity product, ProductCategory category) {
  return switch (category) {
    ProductCategory.all => true,
    ProductCategory.featured => product.isFeaturedItem,
    ProductCategory.organic => product.isOrganic,
    ProductCategory.topRated => product.avgRating >= kTopRatedMinRating,
  };
}

/// Count per category, for the chips row. Every category is
/// present in the result, even when its count is zero.
Map<ProductCategory, int> productCategoryCounts(List<ProductEntity> products) {
  return {
    for (final category in ProductCategory.values)
      category: products.where((p) => productInCategory(p, category)).length,
  };
}

/// Featured products for the offers banner, best rated first.
/// No discount is invented: the banner shows the real price.
List<ProductEntity> featuredProducts(List<ProductEntity> products) {
  final featured = products.where((p) => p.isFeaturedItem).toList();
  featured.sort((a, b) => b.avgRating.compareTo(a.avgRating));
  return featured;
}

/// Lowest/highest price in [products], or null when empty.
/// Used to bound the price-range slider with real data.
({num min, num max})? productPriceBounds(List<ProductEntity> products) {
  if (products.isEmpty) return null;
  var min = products.first.price;
  var max = products.first.price;
  for (final product in products.skip(1)) {
    if (product.price < min) min = product.price;
    if (product.price > max) max = product.price;
  }
  return (min: min, max: max);
}

/// Applies [criteria] to [products] and returns a new list;
/// the input is never mutated. Sorting is stable: equal items
/// keep their backend order.
List<ProductEntity> applyProductFilter(
  List<ProductEntity> products,
  ProductFilterCriteria criteria,
) {
  final query = normalizeSearchText(criteria.query);
  final filtered = <(int, ProductEntity)>[];
  for (var i = 0; i < products.length; i++) {
    final product = products[i];
    if (!productInCategory(product, criteria.category)) continue;
    if (query.isNotEmpty &&
        !anySearchFieldMatches([
          product.name,
          product.nameAr,
          product.nameEn,
          product.code,
        ], query)) {
      continue;
    }
    if (criteria.minPrice != null && product.price < criteria.minPrice!) {
      continue;
    }
    if (criteria.maxPrice != null && product.price > criteria.maxPrice!) {
      continue;
    }
    if (product.avgRating < criteria.minRating) continue;
    if (criteria.onlyOrganic && !product.isOrganic) continue;
    if (criteria.onlyFeatured && !product.isFeaturedItem) continue;
    filtered.add((i, product));
  }

  int compare((int, ProductEntity) a, (int, ProductEntity) b) {
    final result = switch (criteria.sort) {
      ProductSort.relevance => 0,
      ProductSort.priceAsc => a.$2.price.compareTo(b.$2.price),
      ProductSort.priceDesc => b.$2.price.compareTo(a.$2.price),
      ProductSort.rating => b.$2.avgRating.compareTo(a.$2.avgRating),
      ProductSort.nameAsc => normalizeSearchText(
        a.$2.name,
      ).compareTo(normalizeSearchText(b.$2.name)),
    };
    return result != 0 ? result : a.$1.compareTo(b.$1);
  }

  filtered.sort(compare);
  return filtered.map((entry) => entry.$2).toList();
}

/// Rating summary for the details screen, computed from the
/// reviews embedded in the product when present and falling
/// back to the stored aggregates otherwise.
class ProductRatingSummary {
  const ProductRatingSummary({
    required this.average,
    required this.count,
    required this.distribution,
  });

  final double average;
  final int count;

  /// Reviews per star bucket, keys 1..5 always present.
  final Map<int, int> distribution;

  int get positiveCount => (distribution[4] ?? 0) + (distribution[5] ?? 0);
}

ProductRatingSummary productRatingSummary(ProductEntity product) {
  final distribution = {for (var star = 1; star <= 5; star++) star: 0};
  final visible = product.visibleReviews;
  if (visible.isEmpty) {
    return ProductRatingSummary(
      average: product.avgRating.toDouble(),
      count: product.ratingCount,
      distribution: distribution,
    );
  }
  var total = 0.0;
  for (final review in visible) {
    total += review.ratting;
    final bucket = review.ratting.round().clamp(1, 5).toInt();
    distribution[bucket] = distribution[bucket]! + 1;
  }
  return ProductRatingSummary(
    average: total / visible.length,
    count: visible.length,
    distribution: distribution,
  );
}

/// `55` instead of `55.0`, `55.5` stays `55.5`.
String formatPriceValue(num price) {
  if (price == price.roundToDouble()) return price.toInt().toString();
  return price.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');
}

/// Heuristic for showing the offline state instead of the
/// generic error state. The repos surface raw exception text,
/// so match the well-known network failure markers.
bool looksLikeOfflineError(String message) {
  final text = message.toLowerCase();
  return text.contains('socket') ||
      text.contains('network') ||
      text.contains('unavailable') ||
      text.contains('connection') ||
      text.contains('offline') ||
      text.contains('timeout');
}
