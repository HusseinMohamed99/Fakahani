import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/promo_banner.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/features/checkout/data/model/order_model.dart';
import 'package:fakahani/features/checkout/data/model/order_preview_model.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_slot.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_zone.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/notifications/data/stock_alert_store.dart';
import 'package:fakahani/features/notifications/domain/app_notification.dart';
import 'package:fakahani/features/notifications/domain/stock_alert.dart';
import 'package:fakahani/core/theming/theming_manager.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/delivery_slot_selector.dart';
import 'package:fakahani/features/home/presentation/views/widgets/promo_banners_carousel.dart';
import 'package:fakahani/features/storefront/data/storefront_store.dart';
import 'package:fakahani/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ProductEntity product({
  String code = 'mango',
  int? stock = 0,
  bool isActive = true,
  double price = 100,
}) {
  return ProductEntity(
    name: 'Mango',
    nameAr: 'مانجو',
    nameEn: 'Mango',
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

void main() {
  group('promo banners: active window and order', () {
    final now = DateTime(2026, 12, 12, 12);
    PromoBanner banner(
      String id, {
      bool active = true,
      int sort = 0,
      DateTime? start,
      DateTime? end,
    }) => PromoBanner(
      id: id,
      titleAr: 'عرض $id',
      titleEn: 'Offer $id',
      isActive: active,
      sortOrder: sort,
      startAt: start,
      endAt: end,
    );

    test('only active in-window banners are visible, in admin order', () {
      final visible = visibleBanners([
        banner('third', sort: 3),
        banner('off', active: false),
        banner('future', start: now.add(const Duration(days: 1))),
        banner('expired', end: now.subtract(const Duration(days: 1))),
        banner('first', sort: 1),
        banner(
          'windowed',
          sort: 2,
          start: now.subtract(const Duration(days: 1)),
          end: now.add(const Duration(days: 1)),
        ),
      ], now);
      expect(visible.map((b) => b.id), ['first', 'windowed', 'third']);
    });

    test('window boundaries are inclusive', () {
      expect(banner('a', start: now).isVisibleAt(now), isTrue);
      expect(banner('b', end: now).isVisibleAt(now), isTrue);
      expect(
        banner(
          'c',
          start: now.add(const Duration(seconds: 1)),
        ).isVisibleAt(now),
        isFalse,
      );
      expect(
        banner(
          'd',
          end: now.subtract(const Duration(seconds: 1)),
        ).isVisibleAt(now),
        isFalse,
      );
    });

    test('parsing is tolerant and round-trips', () {
      final parsed = PromoBanner.fromJson({
        'id': 'eid',
        'titleAr': 'عرض العيد',
        'imageUrl': 'https://example.com/eid.png',
        'targetType': 'category',
        'targetId': 'fruits',
        'isActive': true,
        'sortOrder': '2',
        'startAt': '2026-12-01T00:00:00.000',
        'endAt': '2026-12-31T23:59:59.000',
      });
      expect(parsed.targetType, BannerTargetType.category);
      expect(parsed.sortOrder, 2);
      expect(parsed.titleFor(isArabic: false), 'عرض العيد');
      final again = PromoBanner.fromJson(parsed.toJson());
      expect(again.id, 'eid');
      expect(again.endAt, parsed.endAt);
      // Unknown target types fall back to deals, never crash.
      expect(BannerTargetType.parse('weird'), BannerTargetType.deals);
      expect(BannerTargetType.parse(null), BannerTargetType.deals);
    });
  });

  group('delivery zones: fee math', () {
    const zone = DeliveryZone(
      id: 'nasr-city',
      nameAr: 'مدينة نصر',
      nameEn: 'Nasr City',
      fee: 40,
      freeThreshold: 800,
      slots: ['today_9_12', 'tomorrow_9_12'],
    );

    test('zone fee and free threshold govern', () {
      expect(zone.feeFor(subtotal: 500), 40);
      expect(zone.feeFor(subtotal: 800), 0);
      expect(zone.feeFor(subtotal: 2000), 0);
      expect(zone.feeFor(subtotal: 0), 0);
    });

    test('coupon cancels free delivery in a zone too', () {
      expect(zone.feeFor(subtotal: 2000, hasCoupon: true), 40);
      final breakdown = PriceBreakdown.compute(
        subtotal: 2000,
        couponDiscount: 100,
        zone: zone,
      );
      expect(breakdown.deliveryFee, 40);
      expect(breakdown.total, 1940);
    });

    test('no zone = existing rule exactly (60, free >= 1500, coupon)', () {
      expect(deliveryFeeWithZone(subtotal: 1499), 60);
      expect(deliveryFeeWithZone(subtotal: 1500), 0);
      expect(deliveryFeeWithZone(subtotal: 1500, hasCoupon: true), 60);
      expect(deliveryFeeWithZone(subtotal: 0), 0);
      final breakdown = PriceBreakdown.compute(subtotal: 1000);
      expect(breakdown.deliveryFee, CartEntity.deliveryFee);
      expect(breakdown.total, 1060);
    });

    test('zone without a free threshold is never free', () {
      const flat = DeliveryZone(id: 'far', nameEn: 'Far', fee: 90);
      expect(flat.feeFor(subtotal: 100000), 90);
    });

    test('zone slots constrain the selector', () {
      final available = DeliverySlots.availableAt(DateTime(2026, 12, 12, 8));
      expect(zone.filterSlots(available).map((s) => s.id), [
        'today_9_12',
        'tomorrow_9_12',
      ]);
      expect(zone.allowsSlot('today_12_15'), isFalse);
      const open = DeliveryZone(id: 'open', nameEn: 'Open', fee: 10);
      expect(open.filterSlots(available), available);
      expect(open.allowsSlot('today_12_15'), isTrue);
    });

    test('active zones only, admin order; parsing tolerant', () {
      final zones = activeZones([
        const DeliveryZone(id: 'b', nameEn: 'B', fee: 10, sortOrder: 2),
        const DeliveryZone(id: 'off', nameEn: 'Off', fee: 10, isActive: false),
        const DeliveryZone(id: 'a', nameEn: 'A', fee: 10, sortOrder: 1),
      ]);
      expect(zones.map((z) => z.id), ['a', 'b']);
      final parsed = DeliveryZone.fromJson({
        'id': 'z1',
        'nameAr': 'المعادي',
        'fee': '35',
        'freeThreshold': 600,
        'slots': ['today_9_12'],
      });
      expect(parsed.fee, 35);
      expect(parsed.nameFor(isArabic: false), 'المعادي');
      expect(DeliveryZone.fromJson(parsed.toJson()).slots, ['today_9_12']);
    });
  });

  group('gift wrapping fee', () {
    test('fee parsing: honest default 0', () {
      expect(parseGiftWrappingFee(null), 0);
      expect(parseGiftWrappingFee(const {}), 0);
      expect(parseGiftWrappingFee({'giftWrappingFee': -5}), 0);
      expect(parseGiftWrappingFee({'giftWrappingFee': 'abc'}), 0);
      expect(parseGiftWrappingFee({'giftWrappingFee': 25}), 25);
    });

    test('wrapping fee is inside the total', () {
      final breakdown = PriceBreakdown.compute(
        subtotal: 500,
        giftWrappingFee: 25,
      );
      expect(breakdown.giftWrappingFee, 25);
      expect(breakdown.deliveryFee, 60);
      expect(breakdown.total, 585);
      // Empty cart: no fees at all.
      final empty = PriceBreakdown.compute(subtotal: 0, giftWrappingFee: 25);
      expect(empty.total, 0);
      expect(empty.giftWrappingFee, 0);
    });

    test('order entity: gift + wrapping + zone persist on the order', () {
      final cart = CartEntity([
        CartItemEntity(productEntity: product(stock: 5), quantity: 2),
      ]);
      final order = OrderEntity(
        cart,
        userID: 'user-1',
        shippingAddressEntity: ShippingAddressEntity(),
      );
      order.isGift = true;
      order.giftRecipientName = 'Mona';
      order.giftMessage = 'Happy birthday';
      order.giftWrapping = true;
      order.giftWrappingFeeRate = 30;
      order.deliveryZone = const DeliveryZone(
        id: 'zamalek',
        nameAr: 'الزمالك',
        nameEn: 'Zamalek',
        fee: 45,
        freeThreshold: 1000,
      );
      // Subtotal 200 + zone fee 45 + wrapping 30.
      expect(order.breakdown.total, 275);

      final model = OrderModel.fromEntity(order);
      final json = model.toJson();
      expect(json['totalPrice'], 275);
      expect(json['giftWrapping'], isTrue);
      expect(json['giftWrappingFee'], 30);
      expect(json['deliveryZoneId'], 'zamalek');
      expect(json['deliveryZoneNameAr'], 'الزمالك');
      expect(json['deliveryZoneNameEn'], 'Zamalek');
      expect(json['deliveryZoneFee'], 45);

      final preview = OrderPreviewModel.fromJson({
        ...json,
        'status': 'pending',
        'date': DateTime(2026, 12, 12).toIso8601String(),
      });
      expect(preview.deliveryZoneId, 'zamalek');
      expect(preview.deliveryFee, 45);
      expect(preview.giftWrappingFee, 30);
      expect(preview.deliveryZoneNameFor(isArabic: true), 'الزمالك');

      // Wrapping off: no fee charged or persisted.
      order.giftWrapping = false;
      expect(order.breakdown.total, 245);
      expect(OrderModel.fromEntity(order).toJson()['giftWrappingFee'], isNull);
    });
  });

  group('back-in-stock alerts', () {
    StockAlert alert(String code, {DateTime? notifiedAt}) => StockAlert(
      productCode: code,
      productName: code,
      createdAt: DateTime(2026, 12, 1),
      notifiedAt: notifiedAt,
    );

    test('trigger only when known stock returns', () {
      final triggers = triggeredStockAlerts(
        alerts: [
          alert('mango'),
          alert('fig'),
          alert('date'),
          alert('gone'),
          alert('done', notifiedAt: DateTime(2026, 12, 2)),
        ],
        catalog: [
          product(code: 'mango', stock: 5),
          product(code: 'fig'),
          product(code: 'date', stock: null),
          product(code: 'done', stock: 9),
        ],
      );
      expect(triggers.map((t) => t.alert.productCode), ['mango']);
    });

    test('inactive products never trigger', () {
      final triggers = triggeredStockAlerts(
        alerts: [alert('mango')],
        catalog: [product(code: 'mango', stock: 5, isActive: false)],
      );
      expect(triggers, isEmpty);
    });

    test(
      'service creates in-app + local notification, removes alert',
      () async {
        SharedPreferences.setMockInitialValues({});
        await CachingHelper.init();
        final store = StockAlertStore(null, userIdProvider: () => null);
        final result = await store.add(product(code: 'mango'));
        expect(result, StockAlertSaveResult.savedOnDeviceOnly);
        expect(await store.hasAlert('mango'), isTrue);

        var localShown = 0;
        final service = StockAlertService(
          store,
          userIdProvider: () => null,
          notificationsEnabled: () => true,
          localNotifier: ({required title, required body}) async {
            localShown++;
            expect(body, contains('مانجو'));
          },
        );
        final created = await service.checkCatalog([
          product(code: 'mango', stock: 3),
        ]);
        expect(created, hasLength(1));
        expect(created.single.isStockBack, isTrue);
        expect(created.single.productNameFor(isArabic: true), 'مانجو');
        expect(localShown, 1);
        // Alert removed; a second check creates nothing new.
        expect(await store.hasAlert('mango'), isFalse);
        expect(
          await service.checkCatalog([product(code: 'mango', stock: 3)]),
          isEmpty,
        );
        // The in-app notification is persisted on-device.
        final persisted = store.loadLocalStockNotifications(const {});
        expect(persisted.map((n) => n.id), [created.single.id]);
        final parsed = AppNotification.stockBackFromJson(
          created.single.stockBackToJson(),
          readIds: {created.single.id},
        );
        expect(parsed!.isRead, isTrue);
      },
    );

    test('local notification skipped when notifications are off', () async {
      SharedPreferences.setMockInitialValues({});
      await CachingHelper.init();
      final store = StockAlertStore(null, userIdProvider: () => null);
      await store.add(product(code: 'fig'));
      var localShown = 0;
      final service = StockAlertService(
        store,
        userIdProvider: () => null,
        notificationsEnabled: () => false,
        localNotifier: ({required title, required body}) async {
          localShown++;
        },
      );
      final created = await service.checkCatalog([
        product(code: 'fig', stock: 2),
      ]);
      expect(created, hasLength(1));
      expect(localShown, 0);
    });
  });

  group('stage 4 widgets', () {
    Widget host(Widget child) => MaterialApp(
      theme: ThemingManager.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: Scaffold(body: child),
    );

    testWidgets('live banner shows; no live banner falls back to offers', (
      tester,
    ) async {
      final featured = product(
        code: 'fig',
        stock: 3,
      ).copyWith(isFeaturedItem: true);
      await tester.pumpWidget(
        host(
          PromoBannersCarousel(
            banners: const [
              PromoBanner(
                id: 'eid',
                titleEn: 'Eid fruit box',
                targetType: BannerTargetType.deals,
              ),
            ],
            products: [featured],
            categories: const [],
            onCategorySelected: (_) {},
            now: DateTime(2026, 12, 12),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Eid fruit box'), findsOneWidget);

      await tester.pumpWidget(
        host(
          PromoBannersCarousel(
            banners: const [
              PromoBanner(id: 'off', titleEn: 'Hidden banner', isActive: false),
            ],
            products: [featured],
            categories: const [],
            onCategorySelected: (_) {},
            now: DateTime(2026, 12, 12),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Hidden banner'), findsNothing);
      // Honest fallback: the existing featured-offers banner.
      expect(find.text('Featured Offers'), findsWidgets);
    });

    testWidgets('zone slots constrain the delivery slot selector', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          DeliverySlotSelector(
            selected: const DeliverySlot(
              dayOffset: 1,
              startHour: 9,
              endHour: 12,
            ),
            onSelected: (_) {},
            now: DateTime(2026, 12, 12, 8),
            allowedSlotIds: const ['tomorrow_9_12'],
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('tomorrow_9_12')), findsOneWidget);
      expect(find.byKey(const ValueKey('today_9_12')), findsNothing);
      expect(find.byKey(const ValueKey('tomorrow_12_15')), findsNothing);
    });
  });
}
