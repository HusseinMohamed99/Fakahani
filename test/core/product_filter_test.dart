import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:flutter_test/flutter_test.dart';

ProductEntity _product({
  required String name,
  num price = 50,
  bool featured = false,
  bool organic = false,
  num rating = 0,
  int ratingCount = 0,
  List<ReviewEntity> reviews = const [],
}) {
  return ProductEntity(
    name: name,
    id: name,
    code: name,
    description: '',
    price: price,
    isFeaturedItem: featured,
    expiryMonth: 6,
    numberOfCalories: 50,
    uintAmount: 500,
    isOrganic: organic,
    avgRating: rating,
    ratingCount: ratingCount,
    reviews: reviews,
  );
}

void main() {
  final products = [
    _product(name: 'Mango', price: 80, featured: true, rating: 4.8),
    _product(name: 'Apple', price: 40, organic: true, rating: 4.2),
    _product(name: 'Banana', price: 30, rating: 3.5),
    _product(
      name: 'Avocado',
      price: 120,
      featured: true,
      organic: true,
      rating: 4.9,
    ),
  ];

  group('applyProductFilter', () {
    test('category slices come from real flags only', () {
      expect(
        applyProductFilter(
          products,
          const ProductFilterCriteria(category: ProductCategory.featured),
        ).map((p) => p.name),
        ['Mango', 'Avocado'],
      );
      expect(
        applyProductFilter(
          products,
          const ProductFilterCriteria(category: ProductCategory.organic),
        ).map((p) => p.name),
        ['Apple', 'Avocado'],
      );
      expect(
        applyProductFilter(
          products,
          const ProductFilterCriteria(category: ProductCategory.topRated),
        ).map((p) => p.name),
        ['Mango', 'Apple', 'Avocado'],
      );
    });

    test('query, price range, rating and toggles combine', () {
      final result = applyProductFilter(
        products,
        const ProductFilterCriteria(
          query: 'a',
          minPrice: 35,
          maxPrice: 100,
          minRating: 4,
          onlyOrganic: true,
        ),
      );
      expect(result.map((p) => p.name), ['Apple']);
    });

    test('sorts by price, rating and name without mutating input', () {
      List<String> names(ProductSort sort) {
        return applyProductFilter(
          products,
          ProductFilterCriteria(sort: sort),
        ).map((p) => p.name).toList();
      }

      expect(names(ProductSort.priceAsc), [
        'Banana',
        'Apple',
        'Mango',
        'Avocado',
      ]);
      expect(names(ProductSort.priceDesc), [
        'Avocado',
        'Mango',
        'Apple',
        'Banana',
      ]);
      expect(names(ProductSort.rating), [
        'Avocado',
        'Mango',
        'Apple',
        'Banana',
      ]);
      expect(names(ProductSort.nameAsc), [
        'Apple',
        'Avocado',
        'Banana',
        'Mango',
      ]);
      expect(names(ProductSort.relevance), [
        'Mango',
        'Apple',
        'Banana',
        'Avocado',
      ]);
      expect(products.first.name, 'Mango');
    });

    test('empty input and no matches stay empty', () {
      expect(
        applyProductFilter(const [], const ProductFilterCriteria()),
        isEmpty,
      );
      expect(
        applyProductFilter(products, const ProductFilterCriteria(query: 'zzz')),
        isEmpty,
      );
    });
  });

  group('derived data', () {
    test('category counts include zero categories', () {
      final counts = productCategoryCounts(products);
      expect(counts[ProductCategory.all], 4);
      expect(counts[ProductCategory.featured], 2);
      expect(counts[ProductCategory.organic], 2);
      expect(counts[ProductCategory.topRated], 3);
      expect(productCategoryCounts(const [])[ProductCategory.featured], 0);
    });

    test('featured products are best rated first', () {
      expect(featuredProducts(products).map((p) => p.name), [
        'Avocado',
        'Mango',
      ]);
    });

    test('price bounds use real prices', () {
      final bounds = productPriceBounds(products);
      expect(bounds?.min, 30);
      expect(bounds?.max, 120);
      expect(productPriceBounds(const []), isNull);
    });

    test('rating summary from reviews, then stored aggregates', () {
      final withReviews = _product(
        name: 'Fig',
        rating: 1,
        ratingCount: 99,
        reviews: [
          ReviewEntity(
            id: '1',
            name: 'A',
            image: '',
            ratting: 5,
            date: '',
            reviewDescription: '',
          ),
          ReviewEntity(
            id: '2',
            name: 'B',
            image: '',
            ratting: 3,
            date: '',
            reviewDescription: '',
          ),
        ],
      );
      final summary = productRatingSummary(withReviews);
      expect(summary.average, 4);
      expect(summary.count, 2);
      expect(summary.distribution[5], 1);
      expect(summary.distribution[3], 1);
      expect(summary.positiveCount, 1);

      final stored = productRatingSummary(
        _product(name: 'Pear', rating: 4.5, ratingCount: 12),
      );
      expect(stored.average, 4.5);
      expect(stored.count, 12);
    });

    test('price formatting and offline detection', () {
      expect(formatPriceValue(55), '55');
      expect(formatPriceValue(55.0), '55');
      expect(formatPriceValue(55.5), '55.5');
      expect(looksLikeOfflineError('SocketException: failed'), isTrue);
      expect(looksLikeOfflineError('[cloud_firestore/unavailable]'), isTrue);
      expect(looksLikeOfflineError('permission-denied'), isFalse);
    });
  });

  group('ProductFilterCriteria', () {
    test('copyWith clears the price range only on request', () {
      const criteria = ProductFilterCriteria(minPrice: 10, maxPrice: 90);
      expect(criteria.copyWith(minRating: 4).minPrice, 10);
      expect(criteria.copyWith(clearPriceRange: true).minPrice, isNull);
      expect(criteria.hasActiveFilters, isTrue);
      expect(const ProductFilterCriteria().hasActiveFilters, isFalse);
      expect(criteria.clearedFilters().hasActiveFilters, isFalse);
    });
  });
}
