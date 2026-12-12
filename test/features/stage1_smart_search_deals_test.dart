import 'package:fakahani/core/entities/catalog_category.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/deals/domain/daily_deals.dart';
import 'package:fakahani/features/search/domain/smart_search.dart';
import 'package:flutter_test/flutter_test.dart';

ProductEntity _product({
  required String name,
  String? nameAr,
  String? nameEn,
  num price = 100,
  double? offerPrice,
  DateTime? offerEndsAt,
  bool seasonal = false,
  bool featured = false,
}) {
  return ProductEntity(
    name: name,
    nameAr: nameAr,
    nameEn: nameEn,
    id: name,
    code: name,
    description: '',
    price: price,
    isFeaturedItem: featured,
    expiryMonth: 6,
    numberOfCalories: 50,
    uintAmount: 500,
    reviews: const [],
    offerPrice: offerPrice,
    offerEndsAt: offerEndsAt,
    isSeasonalOffer: seasonal,
  );
}

void main() {
  final categories = [
    const CatalogCategory('citrus', 'موالح', 'Citrus', 1),
    const CatalogCategory('berries', 'توت', 'Berries', 2),
  ];
  final products = [
    _product(
      name: 'Orange',
      nameAr: 'برتقال',
      nameEn: 'Orange',
      featured: true,
    ),
    _product(name: 'Strawberry', nameAr: 'فراولة', nameEn: 'Strawberry'),
    _product(name: 'Mango', nameAr: 'مانجو', nameEn: 'Mango', featured: true),
  ];

  group('smart search suggestions', () {
    test('Arabic-normalized prefix suggestion (ة/ه folding)', () {
      final result = searchSuggestions(
        products: products,
        categories: categories,
        rawQuery: 'فراوله',
        isArabic: true,
      );
      expect(result.map((s) => s.label), contains('فراولة'));
    });

    test('English query matches English name, Arabic label shown', () {
      final result = searchSuggestions(
        products: products,
        categories: categories,
        rawQuery: 'mang',
        isArabic: true,
      );
      expect(result.map((s) => s.label), contains('مانجو'));
    });

    test('category suggestion flagged, empty query none', () {
      final result = searchSuggestions(
        products: products,
        categories: categories,
        rawQuery: 'موال',
        isArabic: true,
      );
      expect(result.first.isCategory, isTrue);
      expect(
        searchSuggestions(
          products: products,
          categories: categories,
          rawQuery: ' ',
          isArabic: true,
        ),
        isEmpty,
      );
    });

    test('popular searches from real categories then featured', () {
      final popular = popularSearches(
        products: products,
        categories: categories,
        isArabic: true,
      );
      expect(popular.take(2), ['موالح', 'توت']);
      expect(popular, contains('برتقال'));
    });
  });

  group('search history', () {
    test('newest first, normalized dedupe, capped', () {
      var history = addToSearchHistory(const [], 'مانجو');
      history = addToSearchHistory(history, 'فراولة');
      history = addToSearchHistory(history, 'مانجو');
      expect(history, ['مانجو', 'فراولة']);
      for (var i = 0; i < 15; i++) {
        history = addToSearchHistory(history, 'بحث $i');
      }
      expect(history.length, maxSearchHistory);
    });

    test('remove and empty query no-op', () {
      expect(removeFromSearchHistory(['مانجو', 'فراولة'], 'مانجو'), ['فراولة']);
      expect(addToSearchHistory(['مانجو'], '  '), ['مانجو']);
    });
  });

  group('daily deals', () {
    final now = DateTime(2026, 12, 12, 10);

    test('only real discounts; seasonal flag alone excluded', () {
      final deals = dailyDeals([
        _product(name: 'A', price: 100, offerPrice: 75),
        _product(name: 'B', price: 100, seasonal: true),
        _product(name: 'C', price: 100, offerPrice: 100),
        _product(name: 'D', price: 100),
      ], now: now);
      expect(deals.map((p) => p.name), ['A']);
      expect(discountPercent(deals.first, now: now), 25);
    });

    test('expired offer excluded; biggest discount first', () {
      final deals = dailyDeals([
        _product(name: 'Small', price: 100, offerPrice: 90),
        _product(name: 'Big', price: 100, offerPrice: 50),
        _product(
          name: 'Expired',
          price: 100,
          offerPrice: 10,
          offerEndsAt: now.subtract(const Duration(hours: 1)),
        ),
      ], now: now);
      expect(deals.map((p) => p.name), ['Big', 'Small']);
    });

    test('hourly deal is soonest ending today, else null', () {
      final hourly = hourlyDeal([
        _product(
          name: 'Later',
          price: 100,
          offerPrice: 80,
          offerEndsAt: DateTime(2026, 12, 12, 20),
        ),
        _product(
          name: 'Soon',
          price: 100,
          offerPrice: 80,
          offerEndsAt: DateTime(2026, 12, 12, 12),
        ),
        _product(
          name: 'Tomorrow',
          price: 100,
          offerPrice: 80,
          offerEndsAt: DateTime(2026, 12, 13, 12),
        ),
      ], now: now);
      expect(hourly?.name, 'Soon');
      expect(
        hourlyDeal([_product(name: 'X', price: 100, offerPrice: 80)], now: now),
        isNull,
      );
    });

    test('countdown to end of day formatting', () {
      expect(timeUntilEndOfDay(now), const Duration(hours: 14));
      expect(formatCountdown(const Duration(hours: 14)), '14:00:00');
      expect(
        formatCountdown(const Duration(minutes: 5, seconds: 3)),
        '00:05:03',
      );
    });
  });
}
