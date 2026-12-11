import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/theming/theming_manager.dart';
import 'package:fakahani/features/checkout/data/checkout_local_store.dart';
import 'package:fakahani/features/checkout/data/model/order_model.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_slot.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/saved_address.dart';
import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';
import 'package:fakahani/features/checkout/presentation/views/saved_addresses_view.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/delivery_slot_selector.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/order_summary_widget.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/domain/repos/cart_repo.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_view_body.dart';
import 'package:fakahani/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

ProductEntity _product(String name, num price) {
  return ProductEntity(
    name: name,
    id: name,
    code: name,
    description: 'Fresh',
    price: price,
    isFeaturedItem: false,
    expiryMonth: 6,
    numberOfCalories: 60,
    uintAmount: 500,
    reviews: const [],
  );
}

class _MemoryStore implements CheckoutKeyValueStore {
  final Map<String, String> values = {};

  @override
  String read(String key) => values[key] ?? '';

  @override
  Future<bool> write(String key, String value) async {
    values[key] = value;
    return true;
  }

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }
}

class _FakeCartRepo implements CartRepo {
  bool cleared = false;

  @override
  Future<void> addProductToCart(ProductEntity productEntity) async {}

  @override
  Future<void> addCartItem(CartItemEntity cartItemEntity) async {}

  @override
  Future<void> removeProductFromCart(CartItemEntity cartItemEntity) async {}

  @override
  Future<CartEntity> getCart() async => CartEntity([]);

  @override
  Future<void> clearCart() async {
    cleared = true;
  }

  @override
  Future<void> updateCartItemQuantity(CartItemEntity updatedItem) async {}

  @override
  Future<void> saveCart(CartEntity cartEntity) async {}
}

Widget _host(Widget child) {
  // ScreenUtilInit: some shared widgets (secondary app bar)
  // read .sp sizes and crash without it.
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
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
    ),
  );
}

void main() {
  group('cart totals and breakdown', () {
    test('subtotal + fixed 60 delivery = final total', () {
      final cart = CartEntity([
        CartItemEntity(productEntity: _product('Mango', 80), quantity: 2),
        CartItemEntity(productEntity: _product('Apple', 40)),
      ]);
      expect(cart.subtotal, 200);
      expect(CartEntity.deliveryFee, 60);
      expect(cart.totalWithDelivery, 260);
      expect(cart.totalQuantity, 3);
    });

    test('empty cart totals zero and no minimum blocks checkout', () {
      final cart = CartEntity([]);
      expect(cart.subtotal, 0);
      expect(cart.totalWithDelivery, 0);
      expect(CartEntity.minOrderAmount, 0);
      expect(cart.meetsMinimumOrder, isTrue);
      expect(
        CartEntity([
          CartItemEntity(productEntity: _product('Apple', 1)),
        ]).meetsMinimumOrder,
        isTrue,
      );
    });

    test('clearCart empties locally and persists via repo', () async {
      final repo = _FakeCartRepo();
      final cubit = CartCubit(repo);
      addTearDown(cubit.close);
      cubit.cartEntity = CartEntity([
        CartItemEntity(productEntity: _product('Mango', 80)),
      ]);
      await cubit.clearCart();
      expect(cubit.cartEntity.cartItems, isEmpty);
      expect(repo.cleared, isTrue);
    });

    test('quantity sync: wishlist counter reads the same cubit', () async {
      final cubit = CartCubit(_FakeCartRepo());
      addTearDown(cubit.close);
      final mango = _product('Mango', 80);
      await cubit.addProduct(mango);
      await cubit.addProduct(mango);
      expect(cubit.getQuantityOf(mango), 2);
      final item = cubit.cartEntity.getCartItem(mango)!;
      await cubit.decreaseQuantity(item);
      expect(cubit.getQuantityOf(mango), 1);
      await cubit.decreaseQuantity(item);
      expect(cubit.getQuantityOf(mango), 0);
      expect(cubit.cartEntity.cartItems, isEmpty);
    });
  });

  group('saved addresses store', () {
    const home = SavedAddress(
      id: 'a1',
      name: 'Hussein',
      phone: '01000000000',
      address: 'Street 9',
      city: 'Cairo',
      floor: '3',
    );
    const work = SavedAddress(
      id: 'a2',
      name: 'Hussein',
      phone: '01000000000',
      address: 'Office Road',
      city: 'Giza',
    );

    test('JSON round-trip and CRUD', () async {
      final memory = _MemoryStore();
      final store = SavedAddressesStore(memory);
      expect(store.load(), isEmpty);

      await store.add(home);
      await store.add(work);
      // A fresh store over the same backing data sees both.
      final reloaded = SavedAddressesStore(memory).load();
      expect(reloaded, [home, work]);

      await store.update(home.copyWith(city: 'Alexandria'));
      expect(store.load().first.city, 'Alexandria');

      await store.delete('a2');
      expect(store.load().map((a) => a.id), ['a1']);
    });

    test('selection persists and clears when deleted', () async {
      final store = SavedAddressesStore(_MemoryStore());
      await store.add(home);
      await store.select('a1');
      expect(store.selected, home);
      await store.delete('a1');
      expect(store.selected, isNull);
      expect(store.selectedId, isNull);
    });

    test('corrupt stored JSON loads as empty, never crashes', () async {
      final memory = _MemoryStore();
      await memory.write('savedAddresses', 'not json');
      expect(SavedAddressesStore(memory).load(), isEmpty);
    });

    test('validation requires name/phone/address/city', () {
      expect(home.isValid, isTrue);
      expect(home.copyWith(name: ' ').isValid, isFalse);
      expect(home.copyWith(phone: '').isValid, isFalse);
      expect(home.copyWith(address: '').isValid, isFalse);
      expect(home.copyWith(city: '').isValid, isFalse);
      final shipping = home.toShippingAddressEntity();
      expect(shipping.isComplete, isTrue);
      expect(shipping.floar, '3');
      expect(shipping.summary, contains('Street 9'));
    });
  });

  group('delivery slots', () {
    test('past today slots are not offered', () {
      final at13 = DateTime(2026, 12, 9, 13);
      final available = DeliverySlots.availableAt(at13);
      expect(available.map((s) => s.id), isNot(contains('today_9_12')));
      expect(available.map((s) => s.id), contains('today_12_15'));
      expect(available.map((s) => s.id), contains('tomorrow_9_12'));
      final late = DateTime(2026, 12, 9, 22);
      expect(DeliverySlots.availableAt(late).every((s) => !s.isToday), isTrue);
    });

    test('selection restores when bookable, else first available', () {
      final at13 = DateTime(2026, 12, 9, 13);
      expect(
        DeliverySlots.resolveSelection('tomorrow_9_12', at13).id,
        'tomorrow_9_12',
      );
      expect(
        DeliverySlots.resolveSelection('today_9_12', at13).id,
        'today_12_15',
      );
      expect(DeliverySlots.resolveSelection(null, at13).id, 'today_12_15');
      expect(DeliverySlots.resolveSelection('bogus', at13).id, 'today_12_15');
    });

    test('last selection persists locally', () async {
      final memory = _MemoryStore();
      final store = DeliverySlotStore(memory);
      await store.save(DeliverySlots.fromId('tomorrow_15_18')!);
      expect(
        store.restore(now: DateTime(2026, 12, 9, 13)).id,
        'tomorrow_15_18',
      );
    });
  });

  group('checkout summary math', () {
    OrderEntity order({DeliverySlot? slot}) {
      return OrderEntity(
        CartEntity([
          CartItemEntity(productEntity: _product('Mango', 80), quantity: 2),
        ]),
        userID: 'u1',
        shippingAddressEntity: ShippingAddressEntity(
          name: 'Hussein',
          phone: '01000000000',
          address: 'Street 9',
          city: 'Cairo',
        ),
        deliverySlot: slot,
      );
    }

    test('order total includes the 60 delivery fee', () {
      final entity = order(slot: DeliverySlots.fromId('today_12_15'));
      expect(entity.calculateShippingCost(), 60);
      expect(entity.calculateTotalPriceAfterDiscountAndShipping(), 220);
      final json = OrderModel.fromEntity(entity).toJson();
      expect(json['totalPrice'], 220);
      expect(json['paymentMethod'], 'Cash');
      expect(json['deliverySlot'], 'today_12_15');
    });

    test('slot field is additive: absent when not chosen', () {
      final json = OrderModel.fromEntity(order()).toJson();
      expect(json.containsKey('deliverySlot'), isFalse);
      expect(json['totalPrice'], 220);
    });
  });

  group('widgets', () {
    setUp(() {
      final view = TestWidgetsFlutterBinding.ensureInitialized()
          .platformDispatcher
          .views
          .first;
      view.physicalSize = const Size(1080, 2400);
      view.devicePixelRatio = 1;
      addTearDown(view.resetPhysicalSize);
      addTearDown(view.resetDevicePixelRatio);
    });

    testWidgets('cart shows breakdown and checkout total', (tester) async {
      final cubit = CartCubit(_FakeCartRepo());
      addTearDown(cubit.close);
      cubit.cartEntity = CartEntity([
        CartItemEntity(productEntity: _product('Mango', 80), quantity: 2),
      ]);
      await tester.pumpWidget(
        _host(
          BlocProvider<CartCubit>.value(
            value: cubit,
            child: const CartViewBody(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Mango'), findsOneWidget);
      expect(find.text('Subtotal'), findsOneWidget);
      expect(find.text('Delivery Fee'), findsOneWidget);
      expect(find.textContaining('220 EGP'), findsWidgets);
      expect(find.text('Clear Cart'), findsOneWidget);
    });

    testWidgets('empty cart shows browse action', (tester) async {
      final cubit = CartCubit(_FakeCartRepo());
      addTearDown(cubit.close);
      var browsed = false;
      await tester.pumpWidget(
        _host(
          BlocProvider<CartCubit>.value(
            value: cubit,
            child: CartViewBody(onBrowse: () => browsed = true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Cart is empty'), findsOneWidget);
      await tester.tap(find.text('Shop Now'));
      expect(browsed, isTrue);
    });

    testWidgets('slot selector reports selection', (tester) async {
      DeliverySlot? selected;
      await tester.pumpWidget(
        _host(
          DeliverySlotSelector(
            selected: DeliverySlots.fromId('today_12_15')!,
            now: DateTime(2026, 12, 9, 13),
            onSelected: (slot) => selected = slot,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Today'), findsNWidgets(3));
      expect(find.text('Tomorrow'), findsNWidgets(4));
      expect(find.text('9:00 – 12:00'), findsOneWidget); // tomorrow only
      await tester.tap(find.text('18:00 – 21:00').first);
      expect(selected?.id, 'today_18_21');
    });

    for (final direction in TextDirection.values) {
      testWidgets('slots scroll on one narrow row in $direction', (
        tester,
      ) async {
        DeliverySlot? picked;
        await tester.pumpWidget(
          _host(
            Center(
              child: SizedBox(
                width: 280,
                child: Directionality(
                  textDirection: direction,
                  child: DeliverySlotSelector(
                    selected: DeliverySlots.all.first,
                    now: DateTime(2026, 12, 9, 8),
                    onSelected: (slot) => picked = slot,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final chips = find.byType(ChoiceChip);
        expect(chips, findsNWidgets(8));
        final first = tester.getCenter(chips.first);
        final last = tester.getCenter(chips.last);
        expect(first.dy, last.dy);
        expect(first.dx < last.dx, direction == TextDirection.ltr);
        await tester.ensureVisible(chips.last);
        await tester.pumpAndSettle();
        await tester.tap(chips.last);
        expect(picked, DeliverySlots.all.last);
      });
    }

    testWidgets('order summary shows items, cash and slot', (tester) async {
      final entity = OrderEntity(
        CartEntity([
          CartItemEntity(productEntity: _product('Mango', 80), quantity: 2),
        ]),
        userID: 'u1',
        shippingAddressEntity: ShippingAddressEntity(
          name: 'Hussein',
          phone: '01000000000',
          address: 'Street 9',
          city: 'Cairo',
        ),
        deliverySlot: DeliverySlots.fromId('tomorrow_9_12'),
      );
      await tester.pumpWidget(
        _host(
          Provider<OrderEntity>.value(
            value: entity,
            child: const SingleChildScrollView(child: OrderSummaryWidget()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Order Summary'), findsOneWidget);
      expect(find.textContaining('Mango × 2'), findsOneWidget);
      expect(find.text('Cash on Delivery'), findsOneWidget);
      expect(find.textContaining('Tomorrow'), findsOneWidget);
      expect(find.textContaining('220 EGP'), findsWidgets);
    });

    testWidgets('saved addresses: add via form, then listed', (tester) async {
      final store = SavedAddressesStore(_MemoryStore());
      await tester.pumpWidget(_host(SavedAddressesView(store: store)));
      await tester.pumpAndSettle();
      expect(find.text('No saved addresses yet'), findsOneWidget);
      await tester.tap(find.text('Add Address').first);
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Hussein');
      await tester.enterText(fields.at(1), '01000000000');
      await tester.enterText(fields.at(2), 'Street 9');
      await tester.enterText(fields.at(3), 'Cairo');
      await tester.tap(find.text('Save Address'));
      await tester.pumpAndSettle();
      expect(find.text('Hussein'), findsOneWidget);
      expect(find.textContaining('Street 9'), findsOneWidget);
      expect(store.load(), hasLength(1));
      expect(store.selected?.city, 'Cairo');
    });
  });
}
