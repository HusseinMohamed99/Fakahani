import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/logic/search_normalization/search_normalization.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/repos/orders_repo/orders_repo_impl.dart';
import 'package:fakahani/core/repos/products_repo/products_repo_impl.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:flutter_test/flutter_test.dart';

ProductEntity _product(String id, {String? nameAr, String? nameEn}) {
  return ProductEntity(
    name: id,
    id: id,
    code: id,
    description: '',
    price: 50,
    isFeaturedItem: false,
    expiryMonth: 0,
    numberOfCalories: 0,
    uintAmount: 1,
    reviews: const [],
    nameAr: nameAr,
    nameEn: nameEn,
  );
}

Map<String, dynamic> _productDoc(String id) => {
      'name': id,
      'id': id,
      'code': id,
      'description': '',
      'price': 50,
      'isFeaturedItem': false,
      'expiryMonth': 0,
      'numberOfCalories': 0,
      'uintAmount': 1,
      'reviews': <dynamic>[],
      // Legacy global flag: must be ignored everywhere.
      'isFavorite': true,
      'isActive': true,
    };

/// In-memory DatabaseServices keyed by full document path,
/// including nested user subcollections.
class _FakeDb implements DatabaseServices, TransactionalDatabaseServices {
  final Map<String, Map<String, dynamic>> docs = {};
  int transactionCalls = 0;
  int balance = 0;
  bool failTransaction = false;

  @override
  Future<dynamic> getData({
    required String path,
    String? documentID,
    Map<String, dynamic>? query,
  }) async {
    if (documentID != null) return docs['$path/$documentID'];
    return docs.entries
        .where((e) => e.key.startsWith('$path/'))
        .where((e) => !e.key.substring(path.length + 1).contains('/'))
        .map((e) => e.value)
        .toList();
  }

  @override
  Future<void> addData({
    required String path,
    required Map<String, dynamic> data,
    String? documentID,
  }) async {
    docs['$path/${documentID ?? 'auto'}'] = data;
  }

  @override
  Future<void> deleteData({
    required String path,
    required String documentID,
  }) async {
    docs.remove('$path/$documentID');
  }

  @override
  Future<void> createOrderWithLoyalty({
    required String orderId,
    required Map<String, dynamic> orderData,
    required String userId,
    required int pointsEarned,
    required int pointsRedeemed,
  }) async {
    transactionCalls++;
    final next = LoyaltyRules.balanceAfter(
      balance: balance,
      earned: pointsEarned,
      redeemed: pointsRedeemed,
    );
    if (failTransaction || next == null) {
      throw StateError('insufficient-loyalty-points');
    }
    docs['orders/$orderId'] = orderData;
    balance = next;
  }

  @override
  Future<void> deleteUserDocumentTree(String userId) async {
    docs.removeWhere((key, _) => key.startsWith('users/$userId'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  group('search normalization', () {
    test('latin case-insensitive', () {
      expect(normalizeSearchText('  ApPlE '), 'apple');
      expect(searchTextMatches('Green Apple', 'APPLE'), isTrue);
    });

    test('arabic letter folding ة/ه ي/ى إ/ا', () {
      expect(searchTextMatches('تفاحة', 'تفاحه'), isTrue);
      expect(searchTextMatches('موسى', 'موسي'), isTrue);
      expect(searchTextMatches('إجاص', 'اجاص'), isTrue);
      expect(searchTextMatches('أناناس', 'اناناس'), isTrue);
      expect(searchTextMatches('آيس كريم', 'ايس'), isTrue);
    });

    test('diacritics and tatweel are ignored', () {
      expect(searchTextMatches('تُفَّاحَة', 'تفاحة'), isTrue);
      expect(searchTextMatches('تفـــاحة', 'تفاحة'), isTrue);
      expect(normalizeSearchText('  عنب   أحمر '), 'عنب احمر');
    });

    test('arabic-indic digits fold to western', () {
      expect(searchTextMatches('عبوة ٥٠٠ جرام', '500'), isTrue);
    });

    test('empty query matches, non-match stays false', () {
      expect(searchTextMatches('تفاحة', '  '), isTrue);
      expect(searchTextMatches('تفاحة', 'موز'), isFalse);
      expect(anySearchFieldMatches([null, '', 'Mango'], 'mango'), isTrue);
    });

    test('product filter searches ar/en/code normalized', () {
      final products = [
        _product('p1', nameAr: 'تفاحة', nameEn: 'Apple'),
        _product('p2', nameAr: 'موز', nameEn: 'Banana'),
      ];
      expect(
        applyProductFilter(
          products,
          const ProductFilterCriteria(query: 'تفاحه'),
        ).map((p) => p.id),
        ['p1'],
      );
      expect(
        applyProductFilter(
          products,
          const ProductFilterCriteria(query: 'BANANA'),
        ).map((p) => p.id),
        ['p2'],
      );
    });
  });

  group('loyalty transaction math', () {
    test('earn and redeem combine', () {
      expect(
        LoyaltyRules.balanceAfter(balance: 100, earned: 5, redeemed: 50),
        55,
      );
      expect(
        LoyaltyRules.balanceAfter(balance: 0, earned: 3, redeemed: 0),
        3,
      );
    });

    test('double-spend is rejected', () {
      expect(
        LoyaltyRules.balanceAfter(balance: 40, earned: 0, redeemed: 50),
        isNull,
      );
      expect(
        LoyaltyRules.balanceAfter(balance: -1, earned: 0, redeemed: 0),
        isNull,
      );
    });
  });

  group('per-user favorites', () {
    test('legacy global flag never surfaces; own favorites do',
        () async {
      final db = _FakeDb()
        ..docs['products/p1'] = _productDoc('p1')
        ..docs['products/p2'] = _productDoc('p2')
        ..docs['users/u1/favorites/p2'] = {'productId': 'p2'};
      final repo = ProductsRepoImpl(db, userIdProvider: () => 'u1');
      final result = await repo.getProducts();
      final products = result.getOrElse(() => []);
      expect(
        products.firstWhere((p) => p.id == 'p1').isFavorite,
        isFalse,
      );
      expect(
        products.firstWhere((p) => p.id == 'p2').isFavorite,
        isTrue,
      );
      final wishlist = await repo.getWishlist();
      expect(
        wishlist.getOrElse(() => []).map((p) => p.id),
        ['p2'],
      );
    });

    test('toggle writes only the user subcollection', () async {
      final db = _FakeDb()..docs['products/p1'] = _productDoc('p1');
      final repo = ProductsRepoImpl(db, userIdProvider: () => 'u1');
      await repo.updateFavoriteStatus(productId: 'p1', isFavorite: true);
      expect(db.docs.containsKey('users/u1/favorites/p1'), isTrue);
      // Product document untouched: no global write.
      expect(db.docs['products/p1']!['isFavorite'], isTrue);
      await repo.updateFavoriteStatus(productId: 'p1', isFavorite: false);
      expect(db.docs.containsKey('users/u1/favorites/p1'), isFalse);
    });

    test('signed out: wishlist empty, toggle throws', () async {
      final db = _FakeDb()..docs['products/p1'] = _productDoc('p1');
      final repo = ProductsRepoImpl(db, userIdProvider: () => null);
      final wishlist = await repo.getWishlist();
      expect(wishlist.getOrElse(() => [_product('x')]), isEmpty);
      expect(
        () => repo.updateFavoriteStatus(
          productId: 'p1',
          isFavorite: true,
        ),
        throwsStateError,
      );
      final products =
          (await repo.getProducts()).getOrElse(() => []);
      expect(products.single.isFavorite, isFalse);
    });
  });

  group('order placement uses the transaction seam', () {
    OrderEntity order({int redeem = 0}) {
      final entity = OrderEntity(
        CartEntity([
          CartItemEntity(productEntity: _product('mango')),
        ]),
        userID: 'u1',
        shippingAddressEntity: ShippingAddressEntity(),
      );
      entity.pointsRedeemed = redeem;
      return entity;
    }

    test('order + points land together, userId duplicated', () async {
      final db = _FakeDb()..balance = 100;
      final repo = OrdersRepoImpl(db);
      final result = await repo.addOrder(orderEntity: order(redeem: 50));
      expect(result.isRight(), isTrue);
      expect(db.transactionCalls, 1);
      final stored = db.docs.values.firstWhere(
        (doc) => doc['userId'] == 'u1',
      );
      expect(stored['uId'], 'u1');
      // 100 - 50 redeemed + earned on the discounted subtotal.
      expect(db.balance, lessThan(100));
      expect(db.balance, greaterThanOrEqualTo(50));
    });

    test('uncoverable redemption fails placement, no order doc',
        () async {
      final db = _FakeDb()..balance = 10;
      final repo = OrdersRepoImpl(db);
      final result = await repo.addOrder(orderEntity: order(redeem: 50));
      expect(result.isLeft(), isTrue);
      expect(
        db.docs.keys.where((key) => key.startsWith('orders/')),
        isEmpty,
      );
      expect(db.balance, 10);
    });
  });
}
