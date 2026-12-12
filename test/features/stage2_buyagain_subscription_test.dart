import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/subscription/domain/weekly_subscription.dart';
import 'package:flutter_test/flutter_test.dart';

ProductEntity product(
  String code, {
  int? stock,
  bool isActive = true,
  num price = 50,
}) {
  return ProductEntity(
    name: code,
    nameAr: 'منتج $code',
    nameEn: 'Product $code',
    id: code,
    code: code,
    description: '',
    price: price,
    isFeaturedItem: false,
    expiryMonth: 0,
    numberOfCalories: 0,
    uintAmount: 1,
    reviews: const [],
    stock: stock,
    isActive: isActive,
  );
}

OrderProductModel line(String code, int quantity) {
  return OrderProductModel(
    name: code,
    nameAr: 'منتج $code',
    nameEn: 'Product $code',
    code: code,
    imageUrl: '',
    price: 10,
    quantity: quantity,
  );
}

void main() {
  group('buy-again live merge', () {
    test('adds available, caps by stock, reports unavailable', () {
      final result = mergeBuyAgain(
        current: CartEntity([]),
        orderProducts: [
          line('A', 2),
          line('B', 5),
          line('C', 1),
          line('D', 1),
          line('E', 1),
        ],
        catalog: [
          product('A', stock: 10),
          product('B', stock: 3),
          product('C', stock: 0),
          product('D', isActive: false),
          // E missing from catalogue.
        ],
        isArabic: false,
      );
      expect(result.addedItems, 2);
      expect(result.addedQuantity, 5); // 2 + capped 3
      expect(result.cappedNames, ['Product B']);
      expect(result.unavailableNames, ['Product C', 'Product D', 'Product E']);
      // Live price, not the stale snapshot price of 10.
      expect(result.cart.cartItems.first.effectiveUnitPrice, 50);
    });

    test('unknown stock is honestly unlimited', () {
      final result = mergeBuyAgain(
        current: CartEntity([]),
        orderProducts: [line('A', 99)],
        catalog: [product('A')],
        isArabic: true,
      );
      expect(result.addedQuantity, 99);
      expect(result.cappedNames, isEmpty);
    });
  });

  group('weekly subscription', () {
    // 2026-12-12 is a Saturday.
    final saturdayMorning = DateTime(2026, 12, 12, 8);
    WeeklySubscription sub({
      int weekday = 6,
      SubscriptionStatus status = SubscriptionStatus.active,
      bool reminder = true,
      double discount = 0,
    }) {
      return WeeklySubscription(
        items: const [SubscriptionItem(productCode: 'FAK-001', quantity: 2)],
        weekday: weekday,
        slotStartHour: 9,
        slotEndHour: 12,
        status: status,
        reminderEnabled: reminder,
        discountPercent: discount,
      );
    }

    test('next delivery today before slot, next week after', () {
      expect(sub().nextDeliveryDate(saturdayMorning), DateTime(2026, 12, 12));
      expect(
        sub().nextDeliveryDate(DateTime(2026, 12, 12, 10)),
        DateTime(2026, 12, 19),
      );
      expect(
        sub(weekday: 1).nextDeliveryDate(saturdayMorning),
        DateTime(2026, 12, 14),
      );
    });

    test('paused/cancelled have no next delivery or reminder', () {
      for (final status in [
        SubscriptionStatus.paused,
        SubscriptionStatus.cancelled,
      ]) {
        expect(sub(status: status).nextDeliveryDate(saturdayMorning), isNull);
        expect(sub(status: status).nextReminderDate(saturdayMorning), isNull);
      }
    });

    test('reminder is 18:00 the day before delivery', () {
      // Delivery Sat 2026-12-19 (slot passed on the 12th).
      final reminder = sub().nextReminderDate(DateTime(2026, 12, 12, 10));
      expect(reminder, DateTime(2026, 12, 18, 18));
      expect(sub(reminder: false).nextReminderDate(saturdayMorning), isNull);
    });

    test('discount is exactly the stored percent, default zero', () {
      expect(sub().totalsFor(1000).discount, 0);
      expect(sub().totalsFor(1000).total, 1000);
      final totals = sub(discount: 10).totalsFor(1000);
      expect(totals.discount, 100);
      expect(totals.total, 900);
    });

    test('json round-trip keeps cash-on-delivery marker', () {
      final original = sub(
        discount: 5,
      ).copyWith(updatedAt: DateTime(2026, 12, 12));
      final json = original.toJson();
      expect(json['paymentMethod'], 'cash_on_delivery');
      final restored = WeeklySubscription.fromJson(json);
      expect(restored.weekday, 6);
      expect(restored.discountPercent, 5);
      expect(restored.items.single.productCode, 'FAK-001');
      expect(restored.items.single.quantity, 2);
    });

    test('admin discount parsing is honest zero when unset', () {
      expect(parseSubscriptionDiscountPercent(null), 0);
      expect(parseSubscriptionDiscountPercent(const {}), 0);
      expect(
        parseSubscriptionDiscountPercent(const {'discountPercent': 15}),
        15,
      );
      expect(
        parseSubscriptionDiscountPercent(const {'discountPercent': 250}),
        100,
      );
    });
  });

  group('reminder from last order', () {
    test('six days after last order at 18:00, null when past', () {
      expect(
        reminderFromLastOrder(
          lastOrderAt: DateTime(2026, 12, 10, 12),
          now: DateTime(2026, 12, 12),
        ),
        DateTime(2026, 12, 16, 18),
      );
      expect(
        reminderFromLastOrder(
          lastOrderAt: DateTime(2026, 12, 1),
          now: DateTime(2026, 12, 12),
        ),
        isNull,
      );
      expect(
        reminderFromLastOrder(lastOrderAt: null, now: DateTime(2026, 12, 12)),
        isNull,
      );
    });
  });
}
