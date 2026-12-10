import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/remote_config/app_gate.dart';
import 'package:fakahani/features/checkout/data/checkout_sync_store.dart';
import 'package:fakahani/features/checkout/domain/entities/saved_address.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:flutter_test/flutter_test.dart';

ProductEntity _product(String id, {int? stock, num price = 50}) {
  return ProductEntity(
    name: id,
    id: id,
    code: id,
    description: '',
    price: price,
    isFeaturedItem: false,
    expiryMonth: 0,
    numberOfCalories: 0,
    uintAmount: 1,
    reviews: const [],
    stock: stock,
  );
}

SavedAddress _address(String id) => SavedAddress(
      id: id,
      name: 'Name $id',
      phone: '0100',
      address: 'Street $id',
      city: 'Cairo',
    );

class _FakeDb implements DatabaseServices {
  final Map<String, Map<String, dynamic>> docs = {};

  @override
  Future<dynamic> getData({
    required String path,
    String? documentID,
    Map<String, dynamic>? query,
  }) async =>
      docs['$path/$documentID'];

  @override
  Future<void> addData({
    required String path,
    required Map<String, dynamic> data,
    String? documentID,
  }) async {
    docs['$path/$documentID'] = data;
  }

  @override
  Future<void> updateData({
    required String path,
    required Map<String, dynamic> data,
    required String documentID,
  }) async {
    final key = '$path/$documentID';
    if (!docs.containsKey(key)) throw Exception('not-found');
    docs[key] = {...docs[key]!, ...data};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  group('stock capping', () {
    test('unknown stock is unlimited', () {
      final cart = CartEntity([]);
      final added = cart.addCartItem(
        CartItemEntity(productEntity: _product('a'), quantity: 50),
      );
      expect(added, 50);
      expect(cart.cartItems.single.canIncrease, isTrue);
    });

    test('quantity caps at known stock when adding and merging', () {
      final cart = CartEntity([]);
      expect(
        cart.addCartItem(
          CartItemEntity(
            productEntity: _product('a', stock: 3),
            quantity: 2,
          ),
        ),
        2,
      );
      expect(
        cart.addCartItem(
          CartItemEntity(
            productEntity: _product('a', stock: 3),
            quantity: 5,
          ),
        ),
        1,
      );
      expect(cart.cartItems.single.quantity, 3);
      expect(cart.cartItems.single.canIncrease, isFalse);
      cart.cartItems.single.increaseQuantity();
      expect(cart.cartItems.single.quantity, 3);
    });

    test('out of stock never enters the cart', () {
      final cart = CartEntity([]);
      expect(
        cart.addCartItem(
          CartItemEntity(productEntity: _product('a', stock: 0)),
        ),
        0,
      );
      expect(cart.cartItems, isEmpty);
    });

    test('over-stock lines are surfaced for checkout', () {
      final cart = CartEntity([
        CartItemEntity(
          productEntity: _product('a', stock: 1),
          quantity: 4,
        ),
        CartItemEntity(productEntity: _product('b', stock: 0)),
      ]);
      expect(cart.overStockLines.length, 2);
      expect(cart.hasOutOfStockLine, isTrue);
    });
  });

  group('minimum order (Remote Config, default 0)', () {
    test('default config has no minimum', () {
      expect(const AppRemoteConfig().minOrderEgp, 0);
      expect(remoteConfigDefaults[RemoteConfigKeys.minOrderEgp], 0);
    });

    test('parses number and string, rejects negative', () {
      expect(
        AppRemoteConfig.fromValues(
          {RemoteConfigKeys.minOrderEgp: 200},
        ).minOrderEgp,
        200,
      );
      expect(
        AppRemoteConfig.fromValues(
          {RemoteConfigKeys.minOrderEgp: '150.5'},
        ).minOrderEgp,
        150.5,
      );
      expect(
        AppRemoteConfig.fromValues(
          {RemoteConfigKeys.minOrderEgp: -10},
        ).minOrderEgp,
        0,
      );
    });

    test('remaining amount math', () {
      expect(
        CartEntity.remainingForMinimum(subtotal: 120, minOrderEgp: 200),
        80,
      );
      expect(
        CartEntity.remainingForMinimum(subtotal: 250, minOrderEgp: 200),
        0,
      );
      expect(
        CartEntity.remainingForMinimum(subtotal: 10, minOrderEgp: 0),
        0,
      );
      expect(
        CartEntity.meetsMinimum(subtotal: 200, minOrderEgp: 200),
        isTrue,
      );
    });
  });

  group('checkout prefs sync', () {
    test('remote addresses win, selection repaired', () {
      final merged = mergeCheckoutPrefs(
        local: CheckoutPrefs(
          addresses: [_address('local')],
          selectedAddressId: 'local',
          deliverySlotId: 'today_9_12',
        ),
        remote: CheckoutPrefs(
          addresses: [_address('remote')],
          selectedAddressId: 'gone',
          deliverySlotId: 'tomorrow_12_15',
        ),
      );
      expect(merged.addresses.single.id, 'remote');
      expect(merged.selectedAddressId, 'remote');
      expect(merged.deliverySlotId, 'tomorrow_12_15');
    });

    test('empty remote keeps local (first sync migration)', () {
      final merged = mergeCheckoutPrefs(
        local: CheckoutPrefs(
          addresses: [_address('local')],
          selectedAddressId: 'local',
        ),
        remote: const CheckoutPrefs(),
      );
      expect(merged.addresses.single.id, 'local');
      expect(merged.selectedAddressId, 'local');
    });

    test('push then pull round-trips through the user doc', () async {
      final db = _FakeDb()
        ..docs['users/u1'] = {'name': 'H', 'isAdmin': false};
      final store = CheckoutSyncStore(db, userIdProvider: () => 'u1');
      await store.push(
        CheckoutPrefs(
          addresses: [_address('a1')],
          selectedAddressId: 'a1',
          deliverySlotId: 'today_12_15',
        ),
      );
      // Existing fields are preserved (update, not overwrite).
      expect(db.docs['users/u1']!['name'], 'H');
      final pulled = await store.pull();
      expect(pulled.addresses.single.id, 'a1');
      expect(pulled.selectedAddressId, 'a1');
      expect(pulled.deliverySlotId, 'today_12_15');
    });

    test('signed out is a silent no-op', () async {
      final db = _FakeDb();
      final store = CheckoutSyncStore(db, userIdProvider: () => null);
      await store.push(CheckoutPrefs(addresses: [_address('a1')]));
      expect(db.docs, isEmpty);
      expect((await store.pull()).isEmpty, isTrue);
    });
  });
}
