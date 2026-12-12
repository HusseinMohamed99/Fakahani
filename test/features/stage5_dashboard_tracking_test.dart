import 'dart:math';

import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/features/admin/domain/dashboard_stats.dart';
import 'package:fakahani/features/checkout/data/model/order_preview_model.dart';
import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/features/checkout/domain/entities/courier_info.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';
import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/recipes/domain/fruit_recipes.dart';
import 'package:fakahani/features/shared_cart/domain/shared_cart.dart';
import 'package:fakahani/features/storefront/data/storefront_store.dart';
import 'package:flutter_test/flutter_test.dart';

ProductEntity product({
  String code = 'FAK-010',
  String nameAr = 'مانجو',
  String nameEn = 'Mango',
  int? stock = 50,
  List<ReviewEntity> reviews = const [],
}) {
  return ProductEntity(
    name: nameEn,
    nameAr: nameAr,
    nameEn: nameEn,
    id: code,
    code: code,
    description: '',
    price: 90,
    isFeaturedItem: false,
    expiryMonth: 0,
    numberOfCalories: 0,
    uintAmount: 1,
    reviews: reviews,
    stock: stock,
  );
}

OrderPreviewEntity order({
  required String id,
  required DateTime date,
  double total = 200,
  String status = 'delivered',
  String userId = 'u1',
  CourierInfo courier = const CourierInfo(),
  List<OrderProductModel> items = const [],
}) {
  return OrderPreviewEntity(
    orderId: id,
    totalPrice: total,
    status: status,
    date: date,
    orderProducts: items,
    userId: userId,
    courier: courier,
    shippingAddress: ShippingAddressEntity(
      name: 'Hussein',
      phone: '0100',
      address: 'Nasr City',
      city: 'Cairo',
    ),
  );
}

OrderProductModel item(String code, int qty, double price) => OrderProductModel(
  name: code,
  nameAr: 'مانجو',
  nameEn: 'Mango',
  code: code,
  imageUrl: '',
  price: price,
  quantity: qty,
);

void main() {
  final now = DateTime(2026, 12, 12, 15);

  group('dashboard stats', () {
    final orders = [
      order(id: 'a', date: now, total: 300, items: [item('FAK-010', 2, 90)]),
      order(
        id: 'b',
        date: now.subtract(const Duration(days: 3)),
        total: 100,
        status: 'received',
        items: [item('FAK-010', 1, 90), item('FAK-004', 4, 80)],
      ),
      order(id: 'c', date: now.subtract(const Duration(days: 20)), total: 500),
      order(
        id: 'd',
        date: now,
        total: 999,
        status: 'cancelled',
        items: [item('FAK-004', 10, 80)],
      ),
      order(id: 'e', date: now.subtract(const Duration(days: 90)), total: 50),
    ];
    final stats = DashboardStats.compute(
      orders: orders,
      products: [
        product(code: 'p1', stock: 0),
        product(code: 'p2', stock: 3),
        product(code: 'p3', stock: null),
        product(code: 'p4', stock: 40),
      ],
      now: now,
    );

    test('windows exclude cancelled orders', () {
      expect(stats.today.sales, 300);
      expect(stats.today.orders, 1);
      expect(stats.week.sales, 400);
      expect(stats.week.orders, 2);
      expect(stats.month.sales, 900);
      expect(stats.allTime.sales, 950);
      expect(stats.week.averageOrder, 200);
    });

    test('chart is exactly 7 days ending today', () {
      expect(stats.lastSevenDays.length, 7);
      expect(stats.lastSevenDays.last.day, DateTime(2026, 12, 12));
      expect(stats.lastSevenDays.last.sales, 300);
      expect(
        stats.lastSevenDays.fold<double>(0, (s, d) => s + d.sales),
        stats.week.sales,
      );
    });

    test('top products rank by quantity, cancelled excluded', () {
      expect(stats.topProducts.first.quantity, 4);
      expect(stats.topProducts.last.quantity, 3);
    });

    test('low stock is known-stock only, lowest first', () {
      expect(stats.lowStock.map((p) => p.code), ['p1', 'p2']);
      expect(stats.outOfStockCount, 1);
      expect(stats.pendingOrders, 1);
      expect(stats.activeOrders, 1);
    });

    test('empty store is honest zeros', () {
      final empty = DashboardStats.compute(
        orders: const [],
        products: const [],
        now: now,
      );
      expect(empty.hasSales, isFalse);
      expect(empty.today.averageOrder, 0);
      expect(empty.topProducts, isEmpty);
      expect(empty.lastSevenDays.every((d) => d.sales == 0), isTrue);
    });
  });

  group('customers aggregation', () {
    test('groups by user, enriches from user docs, sorts by spend', () {
      final customers = aggregateCustomers(
        orders: [
          order(id: 'a', date: now, total: 300, userId: 'u1'),
          order(id: 'b', date: now, total: 100, userId: 'u1'),
          order(
            id: 'c',
            date: now,
            total: 900,
            userId: 'u2',
            status: 'cancelled',
          ),
        ],
        usersById: {
          'u1': {'name': 'Hussein', 'email': 'h@x.com', 'loyaltyPoints': 42},
        },
      );
      expect(customers.first.userId, 'u1');
      expect(customers.first.ordersCount, 2);
      expect(customers.first.totalSpent, 400);
      expect(customers.first.loyaltyPoints, 42);
      expect(customers.last.totalSpent, 0);
    });
  });

  group('admin order filter', () {
    final orders = [
      order(id: 'ord-1', date: now, status: 'received'),
      order(
        id: 'ord-2',
        date: now.subtract(const Duration(days: 2)),
        status: 'preparing',
        courier: const CourierInfo(name: 'Ali', status: CourierStatus.assigned),
      ),
      order(id: 'ord-3', date: now, status: 'delivered'),
    ];

    test('status + today + needs courier + search combine', () {
      expect(
        const AdminOrderFilter(todayOnly: true).apply(orders, now: now).length,
        2,
      );
      expect(
        const AdminOrderFilter(
          needsCourierOnly: true,
        ).apply(orders, now: now).map((o) => o.orderId),
        ['ord-1'],
      );
      expect(
        const AdminOrderFilter(query: 'hussein').apply(orders, now: now).length,
        3,
      );
      expect(
        const AdminOrderFilter(
          status: OrderStatus.preparing,
          query: 'ali',
        ).apply(orders, now: now).single.orderId,
        'ord-2',
      );
    });
  });

  group('courier info', () {
    test('parses stored fields and ETA', () {
      final courier = CourierInfo.fromJson({
        'courierName': ' Ali ',
        'courierPhone': '0111',
        'courierStatus': 'picked_up',
        'courierEtaAt': now.add(const Duration(minutes: 25)).toIso8601String(),
      });
      expect(courier.name, 'Ali');
      expect(courier.status, CourierStatus.pickedUp);
      expect(courier.isAssigned, isTrue);
      expect(courier.minutesUntilEta(now), 25);
    });

    test('absent fields read as honestly unassigned', () {
      final courier = CourierInfo.fromJson(const {});
      expect(courier.status, CourierStatus.unassigned);
      expect(courier.isAssigned, isFalse);
      expect(courier.minutesUntilEta(now), isNull);
    });

    test('order model round-trips userId and courier', () {
      final parsed = OrderPreviewModel.fromJson({
        'orderId': 'x1',
        'totalPrice': 120,
        'status': 'onTheWay',
        'date': now.toIso8601String(),
        'orderProducts': const [],
        'uId': 'legacy-user',
        'courierName': 'Ali',
        'courierStatus': 'nearby',
      });
      expect(parsed.userId, 'legacy-user');
      expect(parsed.courier.status, CourierStatus.nearby);
      expect(parsed.courier.isAssigned, isTrue);
    });
  });

  group('shared family cart', () {
    test('code generation and parsing from share text/link', () {
      final code = generateSharedCartCode(Random(7));
      expect(code, matches(RegExp(r'^FAK-[A-HJ-KM-NP-Z2-9]{6}$')));
      expect(parseSharedCartCode(code), code);
      expect(
        parseSharedCartCode('join us: ${code.toLowerCase()} please'),
        code,
      );
      expect(parseSharedCartCode('https://example.com/cart/$code'), code);
      expect(parseSharedCartCode('no code here'), isNull);
      expect(parseSharedCartCode('FAK-IO01IO'), isNull);
    });

    test('merge combines same lines and respects stock', () {
      final mango = product(stock: 3);
      final merged = mergeSharedCartItems(
        current: [CartItemEntity(productEntity: mango, quantity: 2)],
        incoming: [CartItemEntity(productEntity: mango, quantity: 5)],
      );
      expect(merged.single.quantity, 3);
    });

    test('membership guards', () {
      final cart = SharedCart(
        code: 'FAK-ABC234',
        ownerId: 'owner',
        ownerName: 'Hussein',
        memberIds: const ['owner', 'sister'],
        items: const [],
        updatedAt: now,
      );
      expect(cart.isOwner('owner'), isTrue);
      expect(cart.isMember('sister'), isTrue);
      expect(cart.isMember('stranger'), isFalse);
      expect(cart.shareText(isArabic: false), contains('FAK-ABC234'));
    });
  });

  group('recipes from cart', () {
    test('matches Arabic and English fruit names, best first', () {
      final recipes = recipesForCart([
        CartItemEntity(productEntity: product()),
        CartItemEntity(
          productEntity: product(
            code: 'FAK-011',
            nameAr: 'موز',
            nameEn: 'Banana',
          ),
        ),
        CartItemEntity(
          productEntity: product(
            code: 'FAK-004',
            nameAr: 'فراولة',
            nameEn: 'Strawberry',
          ),
        ),
      ]);
      expect(recipes.first.id, 'strawberry_smoothie');
      expect(recipes.map((r) => r.id), contains('mango_juice'));
    });

    test('empty cart yields no recipes', () {
      expect(recipesForCart(const []), isEmpty);
    });
  });

  group('review moderation visibility', () {
    ReviewEntity review(
      String id, {
      bool hidden = false,
      bool approved = true,
    }) => ReviewEntity(
      id: id,
      name: 'Customer',
      image: '',
      ratting: 5,
      date: '2026-12-12',
      reviewDescription: 'Great',
      isHidden: hidden,
      isApproved: approved,
    );

    test('hidden/unapproved reviews are not customer-visible', () {
      final p = product(
        reviews: [
          review('a'),
          review('b', hidden: true),
          review('c', approved: false),
        ],
      );
      expect(p.visibleReviews.map((r) => r.id), ['a']);
    });

    test('historic reviews without flags stay visible', () {
      final parsed = ReviewEntity.fromMap({
        'id': 'old',
        'name': 'Old',
        'ratting': 4,
      });
      expect(parsed.isVisible, isTrue);
    });
  });

  group('minimum order setting', () {
    test('parse + precedence: Remote Config wins when set', () {
      expect(parseMinOrderEgp({'minOrderEgp': 250}), 250);
      expect(parseMinOrderEgp({'minOrderEgp': -5}), 0);
      expect(parseMinOrderEgp(null), 0);
      expect(
        effectiveMinOrderEgp(remoteConfigValue: 300, storeValue: 100),
        300,
      );
      expect(effectiveMinOrderEgp(remoteConfigValue: 0, storeValue: 100), 100);
    });
  });
}
