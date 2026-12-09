import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/repos/orders_repo/orders_repo_impl.dart';
import 'package:fakahani/features/checkout/data/model/order_model.dart';
import 'package:fakahani/features/checkout/data/model/order_preview_model.dart';
import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:flutter_test/flutter_test.dart';

ProductEntity _product(String code, num price) {
  return ProductEntity(
    name: code,
    id: code,
    code: code,
    description: '',
    price: price,
    isFeaturedItem: false,
    expiryMonth: 0,
    numberOfCalories: 0,
    uintAmount: 1,
    reviews: const [],
  );
}

OrderEntity _order(double subtotal) {
  return OrderEntity(
    CartEntity([
      CartItemEntity(
        productEntity: _product('mango', subtotal),
      ),
    ]),
    userID: 'user-1',
    shippingAddressEntity: ShippingAddressEntity(),
  );
}

/// In-memory DatabaseServices for coupon/loyalty repo tests.
class _FakeDb implements DatabaseServices {
  _FakeDb(this.docs);

  final Map<String, Map<String, dynamic>> docs;
  final List<Map<String, dynamic>> added = [];
  bool failUserUpdate = false;

  @override
  Future<dynamic> getData({
    required String path,
    String? documentID,
    Map<String, dynamic>? query,
  }) async {
    if (documentID != null) return docs['$path/$documentID'];
    final field = query?['field'];
    final value = query?['isEqualTo'];
    return docs.entries
        .where((e) => e.key.startsWith('$path/'))
        .map((e) => e.value)
        .where((doc) => doc[field] == value)
        .toList();
  }

  @override
  Future<void> addData({
    required String path,
    required Map<String, dynamic> data,
    String? documentID,
  }) async {
    added.add(data);
    if (documentID != null) docs['$path/$documentID'] = data;
  }

  @override
  Future<void> updateData({
    required String path,
    required Map<String, dynamic> data,
    required String documentID,
  }) async {
    if (failUserUpdate && path == 'users') {
      throw Exception('points update failed');
    }
    docs['$path/$documentID'] = {
      ...?docs['$path/$documentID'],
      ...data,
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  group('coupon validation', () {
    test('percent coupon with cap', () {
      const coupon = Coupon(
        code: 'SAVE10',
        percentOff: 10,
        maxDiscount: 30,
      );
      final result = coupon.validate(subtotal: 500);
      expect(result.isValid, isTrue);
      expect(result.discount, 30);
      expect(coupon.validate(subtotal: 200).discount, 20);
    });

    test('fixed coupon never exceeds subtotal', () {
      const coupon = Coupon(code: 'FLAT', fixedOff: 80);
      expect(coupon.validate(subtotal: 50).discount, 50);
    });

    test('inactive, expired and below-minimum are rejected', () {
      const inactive = Coupon(
        code: 'OFF',
        percentOff: 10,
        active: false,
      );
      expect(
        inactive.validate(subtotal: 500).status,
        CouponStatus.inactive,
      );
      final expired = Coupon(
        code: 'OLD',
        percentOff: 10,
        expiresAt: DateTime(2026, 1, 1),
      );
      expect(
        expired
            .validate(subtotal: 500, now: DateTime(2026, 6, 1))
            .status,
        CouponStatus.expired,
      );
      const minimum = Coupon(
        code: 'BIG',
        fixedOff: 50,
        minSubtotal: 300,
      );
      expect(
        minimum.validate(subtotal: 200).status,
        CouponStatus.belowMinimum,
      );
      expect(minimum.validate(subtotal: 300).isValid, isTrue);
    });

    test('coupon without a discount definition is invalid', () {
      const coupon = Coupon(code: 'EMPTY');
      expect(
        coupon.validate(subtotal: 500).status,
        CouponStatus.invalidDefinition,
      );
    });

    test('fromJson parses Firestore shape, absent active = true',
        () {
      final coupon = Coupon.fromJson(
        {
          'percentOff': 15,
          'minSubtotal': 100,
          'maxDiscount': 60,
          'expiresAt': '2027-01-01T00:00:00.000',
        },
        documentId: ' save15 ',
      );
      expect(coupon.code, 'SAVE15');
      expect(coupon.active, isTrue);
      expect(coupon.validate(subtotal: 200).discount, 30);
    });
  });

  group('loyalty rules', () {
    test('earn 1 point per full 10 EGP after discounts', () {
      expect(LoyaltyRules.pointsEarned(0), 0);
      expect(LoyaltyRules.pointsEarned(9.99), 0);
      expect(LoyaltyRules.pointsEarned(105), 10);
      expect(LoyaltyRules.pointsEarned(500), 50);
    });

    test('redeem capped by balance, 20% share and minimum', () {
      // 20% of 500 = 100, balance higher.
      expect(
        LoyaltyRules.redeemablePoints(
          balance: 300,
          subtotalAfterCoupon: 500,
        ),
        100,
      );
      // Balance is the cap.
      expect(
        LoyaltyRules.redeemablePoints(
          balance: 60,
          subtotalAfterCoupon: 500,
        ),
        60,
      );
      // Below the 50-point minimum: nothing.
      expect(
        LoyaltyRules.redeemablePoints(
          balance: 40,
          subtotalAfterCoupon: 500,
        ),
        0,
      );
      // Share cap below minimum: nothing.
      expect(
        LoyaltyRules.redeemablePoints(
          balance: 500,
          subtotalAfterCoupon: 200,
        ),
        0,
      );
      expect(LoyaltyRules.discountFor(75), 75);
    });
  });

  group('breakdown math', () {
    test('total = max(subtotal - coupon - loyalty, 0) + 60', () {
      final breakdown = PriceBreakdown.compute(
        subtotal: 500,
        couponDiscount: 50,
        loyaltyDiscount: 90,
      );
      expect(breakdown.total, 420);
      expect(breakdown.deliveryFee, 60);
      expect(breakdown.subtotalAfterDiscounts, 360);
    });

    test('discounts cannot push the payable below zero', () {
      final breakdown = PriceBreakdown.compute(
        subtotal: 100,
        couponDiscount: 80,
        loyaltyDiscount: 80,
      );
      expect(breakdown.loyaltyDiscount, 20);
      expect(breakdown.total, 60);
    });

    test('empty cart totals zero, no delivery fee', () {
      final breakdown = PriceBreakdown.compute(subtotal: 0);
      expect(breakdown.total, 0);
      expect(breakdown.deliveryFee, 0);
    });

    test('order entity totals and points follow the breakdown',
        () {
      final order = _order(500)
        ..couponCode = 'SAVE10'
        ..couponDiscount = 50
        ..pointsRedeemed = 90;
      expect(
        order.calculateTotalPriceAfterDiscountAndShipping(),
        420,
      );
      // Earn on 500 - 50 - 90 = 360 -> 36 points.
      expect(order.pointsEarned, 36);
    });
  });

  group('gift validation', () {
    test('recipient required only for gift orders', () {
      expect(
        validateGift(isGift: false),
        GiftStatus.valid,
      );
      expect(
        validateGift(isGift: true, recipientName: '  '),
        GiftStatus.recipientRequired,
      );
      expect(
        validateGift(isGift: true, recipientName: 'Mona'),
        GiftStatus.valid,
      );
    });
  });

  group('reorder merge', () {
    test('quantities merge by code, new lines added, bad skipped',
        () {
      final current = CartEntity([
        CartItemEntity(
          productEntity: _product('mango', 80),
          quantity: 1,
        ),
      ]);
      final result = mergeReorder(
        current: current,
        orderProducts: [
          OrderProductModel(
            name: 'Mango',
            code: 'mango',
            imageUrl: '',
            price: 80,
            quantity: 2,
          ),
          OrderProductModel(
            name: 'Apple',
            code: 'apple',
            imageUrl: 'https://example.com/a.png',
            price: 40,
            quantity: 3,
          ),
          OrderProductModel(
            name: 'Ghost',
            code: '',
            imageUrl: '',
            price: 10,
            quantity: 1,
          ),
          OrderProductModel(
            name: 'Zero',
            code: 'zero',
            imageUrl: '',
            price: 10,
            quantity: 0,
          ),
        ],
      );
      expect(result.addedItems, 2);
      expect(result.addedQuantity, 5);
      expect(result.skippedItems, 2);
      expect(result.cart.cartItems.length, 2);
      expect(result.cart.cartItems.first.quantity, 3);
      expect(result.cart.subtotal, 3 * 80 + 3 * 40);
      // The original cart is not mutated.
      expect(current.cartItems.first.quantity, 1);
    });
  });

  group('order persistence (additive fields)', () {
    test('coupon, points and gift are stored on the order', () {
      final order = _order(500)
        ..couponCode = 'SAVE10'
        ..couponDiscount = 50
        ..pointsRedeemed = 90
        ..isGift = true
        ..giftRecipientName = ' Mona '
        ..giftMessage = ' Happy birthday ';
      final json = OrderModel.fromEntity(order).toJson();
      expect(json['totalPrice'], 420);
      expect(json['couponCode'], 'SAVE10');
      expect(json['couponDiscount'], 50);
      expect(json['pointsRedeemed'], 90);
      expect(json['pointsEarned'], 36);
      expect(json['isGift'], isTrue);
      expect(json['giftRecipientName'], 'Mona');
      expect(json['giftMessage'], 'Happy birthday');
      expect(json['paymentMethod'], 'Cash');
    });

    test('preview parses additive fields; old orders default', () {
      final preview = OrderPreviewModel.fromJson({
        'orderId': 'o1',
        'totalPrice': 420,
        'status': 'pending',
        'date': '2026-12-09T00:00:00.000',
        'orderProducts': [
          {
            'name': 'Mango',
            'code': 'mango',
            'imageUrl': '',
            'price': 500,
            'quantity': 1,
          },
        ],
        'couponCode': 'SAVE10',
        'couponDiscount': 50,
        'pointsRedeemed': 90,
        'pointsEarned': 36,
        'isGift': true,
        'giftRecipientName': 'Mona',
      });
      expect(preview.couponCode, 'SAVE10');
      expect(preview.isGift, isTrue);
      // 420 total = 360 payable + 60 delivery.
      expect(preview.deliveryFee, 60);

      final legacy = OrderPreviewModel.fromJson({
        'orderId': 'o0',
        'totalPrice': 260,
        'status': 'pending',
        'date': '2026-12-01T00:00:00.000',
        'orderProducts': [
          {
            'name': 'Mango',
            'code': 'mango',
            'imageUrl': '',
            'price': 100,
            'quantity': 2,
          },
        ],
      });
      expect(legacy.couponDiscount, 0);
      expect(legacy.pointsEarned, 0);
      expect(legacy.isGift, isFalse);
      expect(legacy.deliveryFee, 60);
    });
  });

  group('orders repo coupon + loyalty', () {
    test('coupon read by document id and by code field', () async {
      final repo = OrdersRepoImpl(
        _FakeDb({
          'coupons/SAVE10': {'percentOff': 10},
          'coupons/doc1': {'code': 'FLAT50', 'fixedOff': 50},
        }),
      );
      expect((await repo.getCoupon(' save10 '))?.percentOff, 10);
      expect((await repo.getCoupon('FLAT50'))?.fixedOff, 50);
      expect(await repo.getCoupon('NOPE'), isNull);
    });

    test('balance absent = 0', () async {
      final repo = OrdersRepoImpl(_FakeDb({}));
      expect(await repo.getLoyaltyBalance('user-1'), 0);
    });

    test('placing an order earns and redeems points', () async {
      final db = _FakeDb({
        'users/user-1': {'name': 'H', 'loyaltyPoints': 200},
      });
      final repo = OrdersRepoImpl(db);
      final order = _order(500)
        ..couponDiscount = 50
        ..pointsRedeemed = 90;
      final result = await repo.addOrder(orderEntity: order);
      expect(result.isRight(), isTrue);
      // 200 - 90 redeemed + 36 earned.
      expect(db.docs['users/user-1']?['loyaltyPoints'], 146);
      expect(db.added.single['pointsEarned'], 36);
    });

    test('order still succeeds when the points update fails',
        () async {
      final db = _FakeDb({
        'users/user-1': {'name': 'H', 'loyaltyPoints': 200},
      })..failUserUpdate = true;
      final repo = OrdersRepoImpl(db);
      final result = await repo.addOrder(
        orderEntity: _order(500),
      );
      expect(result.isRight(), isTrue);
      expect(db.added.length, 1);
    });
  });
}
