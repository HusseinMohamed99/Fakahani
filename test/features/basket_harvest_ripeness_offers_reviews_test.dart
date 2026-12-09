import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/product_options.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/logic/product_extras/product_extras.dart';
import 'package:fakahani/core/models/product_model.dart';
import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';
import 'package:fakahani/features/review/domain/review_eligibility.dart';
import 'package:flutter_test/flutter_test.dart';

ProductEntity _product(
  String code,
  num price, {
  String? name,
  bool featured = false,
  DateTime? harvestDate,
  String? originAr,
  double? pricePerKg,
  double? pricePerPiece,
  ProductUnit? unit,
  double? offerPrice,
  DateTime? offerEndsAt,
  bool isSeasonalOffer = false,
}) {
  return ProductEntity(
    name: name ?? code,
    id: code,
    code: code,
    description: '',
    price: price,
    isFeaturedItem: featured,
    expiryMonth: 0,
    numberOfCalories: 0,
    uintAmount: 1,
    reviews: const [],
    harvestDate: harvestDate,
    originAr: originAr,
    pricePerKg: pricePerKg,
    pricePerPiece: pricePerPiece,
    unit: unit,
    offerPrice: offerPrice,
    offerEndsAt: offerEndsAt,
    isSeasonalOffer: isSeasonalOffer,
  );
}

void main() {
  group('weekly basket', () {
    test('parses stored basket tolerantly', () {
      final basket = WeeklyBasket.fromJson({
        'id': 'b1',
        'nameAr': 'سلة الأسبوع',
        'nameEn': 'Weekly basket',
        'price': 300,
        'items': [
          {'productCode': 'mango', 'quantity': 2},
          {'code': 'banana', 'qty': 1},
          {'productCode': '', 'quantity': 5},
          {'productCode': 'bad', 'quantity': 0},
          'junk',
        ],
      });
      expect(basket.items.length, 2);
      expect(basket.items.first.quantity, 2);
      expect(basket.price, 300);
      expect(basket.nameFor(isArabic: true), 'سلة الأسبوع');
      expect(basket.nameFor(isArabic: false), 'Weekly basket');
    });

    test('resolve reports missing codes and real total', () {
      final basket = WeeklyBasket.fromJson({
        'items': [
          {'productCode': 'mango', 'quantity': 2},
          {'productCode': 'ghost', 'quantity': 1},
        ],
      });
      final resolved = resolveBasket(basket, [
        _product('mango', 50),
      ]);
      expect(resolved.lines.length, 1);
      expect(resolved.missingCodes, ['ghost']);
      expect(resolved.itemsTotal, 100);
      expect(resolved.totalQuantity, 2);
    });

    test('fallback composes best-selling then featured, '
        'distinct, capped, no invented discount', () {
      final best = [_product('a', 10), _product('b', 20)];
      final all = [
        _product('b', 20),
        _product('c', 30, featured: true),
        _product('d', 40),
        _product('e', 50),
      ];
      final basket = composeFallbackBasket(
        bestSelling: best,
        products: all,
        maxItems: 3,
      )!;
      expect(basket.isFallback, isTrue);
      expect(
        basket.items.map((i) => i.productCode),
        ['a', 'b', 'c'],
      );
      final resolved = resolveBasket(basket, [...best, ...all]);
      // Sum of real prices only.
      expect(resolved.itemsTotal, 10 + 20 + 30);
    });

    test('fallback is null for an empty catalogue and '
        'stored baskets win over fallback', () {
      expect(
        composeFallbackBasket(bestSelling: const [], products: const []),
        isNull,
      );
      final shown = basketsToShow(
        stored: [
          const WeeklyBasket(
            id: 's',
            items: [BasketItemSpec(productCode: 'a')],
          ),
        ],
        bestSelling: [_product('b', 5)],
        products: [_product('a', 10), _product('b', 5)],
      );
      expect(shown.single.basket.isFallback, isFalse);
    });

    test('merge adds quantities onto matching lines only', () {
      final mango = _product('mango', 50);
      final current = CartEntity([
        CartItemEntity(productEntity: mango, quantity: 1),
        CartItemEntity(
          productEntity: mango,
          quantity: 1,
          ripeness: RipenessChoice.ripenAtHome,
        ),
      ]);
      final resolved = resolveBasket(
        const WeeklyBasket(
          id: 'b',
          items: [
            BasketItemSpec(productCode: 'mango', quantity: 2),
          ],
        ),
        [mango],
      );
      final result = mergeBasketIntoCart(
        current: current,
        basket: resolved,
      );
      expect(result.addedQuantity, 2);
      expect(result.cart.cartItems.length, 2);
      expect(result.cart.getQuantity(mango), 4);
      // Input cart untouched.
      expect(current.getQuantity(mango), 2);
    });
  });

  group('harvest of today', () {
    final now = DateTime(2026, 12, 9, 18);
    test('today/yesterday by calendar day, older/future out', () {
      expect(harvestAge(DateTime(2026, 12, 9, 1), now),
          HarvestAge.today);
      expect(harvestAge(DateTime(2026, 12, 8, 23), now),
          HarvestAge.yesterday);
      expect(harvestAge(DateTime(2026, 12, 7), now), isNull);
      expect(harvestAge(DateTime(2026, 12, 10), now), isNull);
      expect(harvestAge(null, now), isNull);
    });

    test('section list is freshest first and hides when empty',
        () {
      final products = [
        _product('old', 10, harvestDate: DateTime(2026, 12, 1)),
        _product('yday', 10, harvestDate: DateTime(2026, 12, 8)),
        _product('today', 10, harvestDate: DateTime(2026, 12, 9)),
        _product('none', 10),
      ];
      expect(
        harvestProducts(products, now: now).map((p) => p.code),
        ['today', 'yday'],
      );
      expect(harvestProducts([_product('x', 1)], now: now),
          isEmpty);
    });

    test('model parsing accepts ISO, epoch, seconds map, '
        'governorate fallback', () {
      final model = ProductModel.fromJson({
        'name': 'Mango',
        'id': '1',
        'code': 'mango',
        'price': 50,
        'harvestDate': '2026-12-09T06:00:00.000',
        'governorate': 'Ismailia',
        'offerEndsAt': {'seconds': 1798761600},
      });
      expect(model.harvestDate, DateTime(2026, 12, 9, 6));
      expect(model.origin, 'Ismailia');
      expect(model.offerEndsAt, isNotNull);
      final epoch = ProductModel.fromJson({
        'name': 'x',
        'id': '2',
        'code': 'x',
        'price': 1,
        'harvestDate': 1765324800000,
      });
      expect(epoch.harvestDate, isNotNull);
    });
  });

  group('seasonal offers + countdown', () {
    final now = DateTime(2026, 12, 9, 12);
    test('only live stored offers, soonest ending first', () {
      final products = [
        _product('featured-only', 100, featured: true),
        _product('expired', 100,
            offerPrice: 80,
            offerEndsAt: DateTime(2026, 12, 8)),
        _product('later', 100,
            offerPrice: 90,
            offerEndsAt: DateTime(2026, 12, 20)),
        _product('soon', 100,
            isSeasonalOffer: true,
            offerEndsAt: DateTime(2026, 12, 11)),
        _product('fake', 100, offerPrice: 120),
      ];
      expect(
        seasonalOffers(products, now: now).map((p) => p.code),
        ['soon', 'later'],
      );
    });

    test('effective price uses live offer price only', () {
      final live = _product('a', 100,
          offerPrice: 75, offerEndsAt: DateTime(2026, 12, 20));
      final expired = _product('b', 100,
          offerPrice: 75, offerEndsAt: DateTime(2026, 12, 1));
      expect(effectivePrice(live, now: now), 75);
      expect(effectivePrice(expired, now: now), 100);
      expect(effectivePrice(_product('c', 60), now: now), 60);
    });

    test('countdown parts and expiry', () {
      final parts = offerCountdownParts(
        DateTime(2026, 12, 11, 15, 30),
        now: now,
      )!;
      expect(parts.days, 2);
      expect(parts.hours, 3);
      expect(parts.minutes, 30);
      expect(offerCountdownParts(null, now: now), isNull);
      expect(
        offerCountdownParts(DateTime(2026, 12, 9, 12), now: now),
        isNull,
      );
    });
  });

  group('unit pricing', () {
    test('both prices give a choice; one gives one option; '
        'none keeps historic per-kg price', () {
      final both = _product('a', 100,
          pricePerKg: 100, pricePerPiece: 15);
      expect(unitPriceOptions(both).length, 2);
      expect(priceForUnit(both, ProductUnit.piece), 15);
      expect(priceForUnit(both, ProductUnit.kg), 100);

      final pieceOnly = _product('b', 20,
          unit: ProductUnit.piece, pricePerPiece: 20);
      expect(unitPriceOptions(pieceOnly).single.unit,
          ProductUnit.piece);

      final plain = _product('c', 60);
      final option = unitPriceOptions(plain).single;
      expect(option.unit, ProductUnit.kg);
      expect(option.price, 60);
    });

    test('unitPrice maps to the declared unit', () {
      final piece = ProductModel.fromJson({
        'name': 'x',
        'id': '1',
        'code': 'x',
        'price': 20,
        'unit': 'piece',
        'unitPrice': 18,
      });
      expect(piece.pricePerPiece, 18);
      expect(piece.pricePerKg, isNull);
      final kg = ProductModel.fromJson({
        'name': 'x',
        'id': '1',
        'code': 'x',
        'price': 20,
        'unitPrice': 18,
      });
      expect(kg.pricePerKg, 18);
    });
  });

  group('ripeness + cart lines', () {
    test('default ready; variants are separate lines; '
        'totals use chosen unit price', () {
      final mango = _product('mango', 100,
          pricePerKg: 100, pricePerPiece: 15);
      final cart = CartEntity([]);
      cart.addCartItem(CartItemEntity(productEntity: mango));
      cart.addCartItem(CartItemEntity(
        productEntity: mango,
        quantity: 2,
        ripeness: RipenessChoice.ripenAtHome,
        unit: ProductUnit.piece,
        unitPrice: 15,
      ));
      cart.addCartItem(CartItemEntity(productEntity: mango));
      expect(cart.cartItems.length, 2);
      expect(cart.getQuantity(mango), 4);
      expect(cart.subtotal, 100 * 2 + 15 * 2);
      expect(
        cart.getCartItem(mango)!.ripeness,
        RipenessChoice.readyToEat,
      );
    });

    test('order snapshot carries ripeness, unit, charged price',
        () {
      final item = CartItemEntity(
        productEntity: _product('mango', 100),
        quantity: 3,
        ripeness: RipenessChoice.ripenAtHome,
        unit: ProductUnit.piece,
        unitPrice: 15,
      );
      final snapshot = OrderProductModel.fromEntity(
        cartItemEntity: item,
      );
      expect(snapshot.price, 15);
      expect(snapshot.ripeness, RipenessChoice.ripenAtHome);
      expect(snapshot.unit, ProductUnit.piece);
      final roundTrip = OrderProductModel.fromJson(
        snapshot.toJson(),
      );
      expect(roundTrip.ripeness, RipenessChoice.ripenAtHome);
      expect(roundTrip.unit, ProductUnit.piece);
      // Legacy snapshot without the fields reads as ready.
      final legacy = OrderProductModel.fromJson({
        'name': 'x',
        'code': 'x',
        'price': 10,
        'quantity': 1,
      });
      expect(legacy.ripeness, RipenessChoice.readyToEat);
      expect(legacy.unit, isNull);
    });
  });

  group('tips', () {
    test('keyword matching ar/en with generic fallback', () {
      expect(
        fruitTipKindFor(_product('a', 1, name: 'موز بلدي')),
        FruitTipKind.banana,
      );
      expect(
        fruitTipKindFor(_product('b', 1, name: 'Strawberries')),
        FruitTipKind.berries,
      );
      expect(
        fruitTipKindFor(_product('c', 1, name: 'برتقال بصرة')),
        FruitTipKind.citrus,
      );
      expect(
        fruitTipKindFor(_product('d', 1, name: 'Mystery fruit')),
        FruitTipKind.generic,
      );
    });
  });

  group('post-delivery reviews', () {
    test('eligibility: delivered only, once per order+product',
        () {
      final reviewed = {reviewMarkerKey('o1', 'mango')};
      expect(
        canReviewOrderProduct(
          status: OrderStatus.delivered,
          orderId: 'o1',
          productCode: 'banana',
          reviewedKeys: reviewed,
        ),
        isTrue,
      );
      expect(
        canReviewOrderProduct(
          status: OrderStatus.delivered,
          orderId: 'o1',
          productCode: 'mango',
          reviewedKeys: reviewed,
        ),
        isFalse,
      );
      expect(
        canReviewOrderProduct(
          status: OrderStatus.onTheWay,
          orderId: 'o2',
          productCode: 'banana',
          reviewedKeys: const {},
        ),
        isFalse,
      );
      expect(
        distinctReviewableCodes(['a', 'a', '', 'b']),
        ['a', 'b'],
      );
    });

    test('review photoUrl/orderId round-trip, absent stays null',
        () {
      final review = ReviewEntity.fromMap({
        'id': 'u_o_a',
        'name': 'H',
        'image': '',
        'ratting': 5,
        'date': '2026-12-09',
        'reviewDescription': 'Great',
        'photoUrl': 'https://example.com/p.jpg',
        'orderId': 'o1',
      });
      expect(review.photoUrl, 'https://example.com/p.jpg');
      expect(review.orderId, 'o1');
      expect(review.toMap()['photoUrl'], review.photoUrl);
      final plain = ReviewEntity.fromMap({'id': 'x'});
      expect(plain.photoUrl, isNull);
      expect(plain.toMap().containsKey('photoUrl'), isFalse);
    });
  });
}
