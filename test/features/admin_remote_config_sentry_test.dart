import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/entities/promo_banner.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/remote_config/app_gate.dart';
import 'package:fakahani/features/admin/data/admin_repo_impl.dart';
import 'package:fakahani/features/admin/domain/admin_gate.dart';
import 'package:fakahani/features/admin/domain/admin_repo.dart';
import 'package:fakahani/features/admin/domain/dashboard_stats.dart';
import 'package:fakahani/features/checkout/domain/entities/courier_info.dart';
import 'package:fakahani/features/admin/domain/admin_validation.dart';
import 'package:fakahani/features/admin/presentation/logic/admin_cubit.dart';
import 'package:fakahani/features/auth/data/models/user_model.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_zone.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('admin gate', () {
    test('document flag is primary', () {
      expect(isAdminUser(documentIsAdmin: true), isTrue);
      expect(isAdminUser(documentIsAdmin: false), isFalse);
      expect(isAdminUser(documentIsAdmin: null), isFalse);
      // A readable document saying false beats a stale cache.
      expect(isAdminUser(documentIsAdmin: false, cachedIsAdmin: true), isFalse);
    });

    test('cached flag only when document unreadable', () {
      expect(isAdminUser(documentReadable: false, cachedIsAdmin: true), isTrue);
      expect(
        isAdminUser(documentReadable: false, cachedIsAdmin: false),
        isFalse,
      );
    });

    test('owner email is allowlisted and allowlist works when set', () {
      expect(adminAllowlistUids, isEmpty);
      expect(
        adminAllowlistEmails,
        contains('hussein.mohamed.software@gmail.com'),
      );
      expect(
        isAdminUser(
          documentIsAdmin: false,
          email: 'Hussein.Mohamed.Software@Gmail.com',
        ),
        isTrue,
      );
      expect(
        isAdminUser(
          documentIsAdmin: false,
          uid: 'u1',
          allowlistUids: const <String>{'u1'},
        ),
        isTrue,
      );
      expect(
        isAdminUser(
          documentIsAdmin: false,
          email: 'Owner@Example.com',
          allowlistEmails: const <String>{'owner@example.com'},
        ),
        isTrue,
      );
      expect(
        isAdminUser(documentIsAdmin: false, uid: 'other', email: 'x@y.z'),
        isFalse,
      );
    });

    test('user model parses additive isAdmin, defaults false', () {
      final UserModel admin = UserModel.fromJson(<String, dynamic>{
        'name': 'A',
        'email': 'a@b.c',
        'uId': 'u1',
        'image': '',
        'isAdmin': true,
      });
      expect(admin.isAdmin, isTrue);
      final UserModel regular = UserModel.fromJson(<String, dynamic>{
        'name': 'B',
        'email': 'b@b.c',
        'uId': 'u2',
        'image': '',
      });
      expect(regular.isAdmin, isFalse);
      // The app never writes isAdmin back.
      expect(admin.toMap().containsKey('isAdmin'), isFalse);
    });
  });

  group('product form validation', () {
    test('valid product passes', () {
      expect(
        validateProductForm(
          const ProductFormInput(
            name: 'Mango',
            code: 'mango-1',
            price: 80,
            stock: 12,
            imageUrl: 'https://example.com/mango.png',
            offerPrice: 65,
            harvestDateText: '2026-12-09',
          ),
        ),
        isEmpty,
      );
    });

    test('problems are reported, not hidden', () {
      final List<AdminFormError> errors = validateProductForm(
        const ProductFormInput(
          name: ' ',
          code: 'bad code',
          price: 0,
          stock: -1,
          imageUrl: 'ftp://x',
          offerPrice: 90,
          harvestDateText: 'not-a-date',
        ),
      );
      expect(errors, contains(AdminFormError.nameRequired));
      expect(errors, contains(AdminFormError.codeInvalid));
      expect(errors, contains(AdminFormError.priceInvalid));
      expect(errors, contains(AdminFormError.stockInvalid));
      expect(errors, contains(AdminFormError.imageUrlInvalid));
      expect(errors, contains(AdminFormError.dateInvalid));
    });

    test('offer must be below price', () {
      expect(
        validateProductForm(
          const ProductFormInput(
            name: 'Mango',
            code: 'mango-1',
            price: 80,
            offerPrice: 80,
          ),
        ),
        contains(AdminFormError.offerPriceInvalid),
      );
    });
  });

  group('coupon form validation', () {
    test('percent and fixed coupons pass', () {
      expect(
        validateCouponForm(
          const CouponFormInput(code: 'fresh10', percentOff: 10),
        ),
        isEmpty,
      );
      expect(
        validateCouponForm(
          const CouponFormInput(
            code: 'SAVE50',
            fixedOff: 50,
            minSubtotal: 300,
            expiresAtText: '2027-01-31',
          ),
        ),
        isEmpty,
      );
    });

    test('missing/invalid discount is reported', () {
      expect(
        validateCouponForm(const CouponFormInput(code: 'X')),
        contains(AdminFormError.couponDiscountRequired),
      );
      expect(
        validateCouponForm(const CouponFormInput(code: 'X', percentOff: 150)),
        contains(AdminFormError.couponPercentInvalid),
      );
      expect(
        validateCouponForm(const CouponFormInput(code: '', percentOff: 10)),
        contains(AdminFormError.codeRequired),
      );
    });
  });

  group('basket form validation', () {
    test('items parse with quantities', () {
      final List<BasketItemSpec>? items = parseBasketItems(
        'mango-1 x 2\norange-1\n\nbanana-1 x 3',
      );
      expect(items, hasLength(3));
      expect(items!.first.quantity, 2);
      expect(items[1].quantity, 1);
    });

    test('malformed lines are reported, never dropped', () {
      expect(parseBasketItems('mango 1 x 2'), isNull);
      expect(parseBasketItems('mango-1 x 0'), isNull);
      expect(parseBasketItems('box-1'), hasLength(1));
      expect(
        validateBasketForm(
          const BasketFormInput(
            id: 'weekly-1',
            nameAr: 'سلة الأسبوع',
            nameEn: '',
            itemsText: '',
          ),
        ),
        contains(AdminFormError.basketItemsRequired),
      );
      expect(
        validateBasketForm(
          const BasketFormInput(
            id: 'weekly-1',
            nameAr: '',
            nameEn: 'Weekly basket',
            itemsText: 'mango-1 x 2',
            price: 250,
          ),
        ),
        isEmpty,
      );
    });
  });

  group('order status transition guard', () {
    test('legal lifecycle only', () {
      expect(
        OrderStatus.received.canTransitionTo(OrderStatus.preparing),
        isTrue,
      );
      expect(
        OrderStatus.received.canTransitionTo(OrderStatus.cancelled),
        isTrue,
      );
      expect(
        OrderStatus.preparing.canTransitionTo(OrderStatus.onTheWay),
        isTrue,
      );
      expect(
        OrderStatus.onTheWay.canTransitionTo(OrderStatus.delivered),
        isTrue,
      );
      expect(
        OrderStatus.received.canTransitionTo(OrderStatus.delivered),
        isFalse,
      );
      expect(
        OrderStatus.delivered.canTransitionTo(OrderStatus.preparing),
        isFalse,
      );
      expect(
        OrderStatus.cancelled.canTransitionTo(OrderStatus.received),
        isFalse,
      );
    });

    test('admin repo refuses illegal transition without writing', () async {
      final _FakeDatabase db = _FakeDatabase(
        orders: <Map<String, dynamic>>[
          <String, dynamic>{'orderId': 'o1', 'status': 'received'},
        ],
      );
      final AdminRepoImpl repo = AdminRepoImpl(db);
      final Either<Failure, void> illegal = await repo.updateOrderStatus(
        orderId: 'o1',
        next: OrderStatus.delivered,
      );
      expect(illegal.isLeft(), isTrue);
      expect(db.updates, isEmpty);

      final Either<Failure, void> legal = await repo.updateOrderStatus(
        orderId: 'o1',
        next: OrderStatus.preparing,
      );
      expect(legal.isRight(), isTrue);
      expect(db.updates.single['status'], 'preparing');
    });

    test('admin check reads the user document flag', () async {
      final AdminRepoImpl repo = AdminRepoImpl(
        _FakeDatabase(userDoc: <String, dynamic>{'isAdmin': true}),
      );
      expect(await repo.checkIsAdmin(userId: 'u1'), isTrue);
      final AdminRepoImpl denied = AdminRepoImpl(
        _FakeDatabase(userDoc: <String, dynamic>{'name': 'x'}),
      );
      expect(
        await denied.checkIsAdmin(userId: 'u1', cachedIsAdmin: true),
        isFalse,
      );
    });
  });

  group('version compare and gate decision', () {
    test('compareVersions', () {
      expect(compareVersions('1.0.3', '1.0.3'), 0);
      expect(compareVersions('1.0.3', '1.0.4'), lessThan(0));
      expect(compareVersions('1.1', '1.0.9'), greaterThan(0));
      expect(compareVersions('2', '1.9.9'), greaterThan(0));
      expect(compareVersions('1.0', '1.0.0'), 0);
      expect(compareVersions('1.0.3+3', '1.0.3'), 0);
      expect(compareVersions('', '0.0.1'), lessThan(0));
    });

    test('defaults never block', () {
      expect(
        appGateDecision(config: const AppRemoteConfig()),
        AppGateDecision.none,
      );
      expect(remoteConfigDefaults[RemoteConfigKeys.forceUpdate], isFalse);
      expect(remoteConfigDefaults[RemoteConfigKeys.maintenanceMode], isFalse);
    });

    test('gate version matches pubspec without the build number', () {
      final line = File(
        'pubspec.yaml',
      ).readAsLinesSync().singleWhere((line) => line.startsWith('version:'));
      final version = line
          .split(':')
          .last
          .split('#')
          .first
          .trim()
          .replaceAll('"', '')
          .replaceAll("'", '')
          .split('+')
          .first;
      expect(appVersion, version);
    });

    test('2.0.1 clears the 2.0.0 minimum and latest version', () {
      const config = AppRemoteConfig(
        minSupportedVersion: '2.0.0',
        latestVersion: '2.0.0',
      );
      expect(
        appGateDecision(config: config, currentVersion: '2.0.1'),
        AppGateDecision.none,
      );
      expect(appGateDecision(config: config), AppGateDecision.none);
    });

    test('force update rules', () {
      // Flag on + newer latest -> force.
      expect(
        appGateDecision(
          config: const AppRemoteConfig(
            minSupportedVersion: '1.0.3',
            latestVersion: '2.0.0',
            forceUpdate: true,
          ),
          currentVersion: '1.0.3',
        ),
        AppGateDecision.forceUpdate,
      );
      // Flag on but already latest -> no block.
      expect(
        appGateDecision(
          config: const AppRemoteConfig(
            minSupportedVersion: '1.0.3',
            latestVersion: '1.0.3',
            forceUpdate: true,
          ),
          currentVersion: '1.0.3',
        ),
        AppGateDecision.none,
      );
      // Below minimum -> force even without the flag.
      expect(
        appGateDecision(
          config: const AppRemoteConfig(minSupportedVersion: '1.1.0'),
          currentVersion: '1.0.3',
        ),
        AppGateDecision.forceUpdate,
      );
      // Newer latest without flag/minimum -> optional, no block.
      expect(
        appGateDecision(
          config: const AppRemoteConfig(
            minSupportedVersion: '1.0.3',
            latestVersion: '2.0.0',
          ),
          currentVersion: '1.0.3',
        ),
        AppGateDecision.none,
      );
    });

    test('maintenance wins and message localizes with fallback', () {
      const AppRemoteConfig config = AppRemoteConfig(
        maintenanceMode: true,
        forceUpdate: true,
        latestVersion: '9.9.9',
        maintenanceMessageEn: 'Back soon',
      );
      expect(
        appGateDecision(config: config, currentVersion: '1.0.3'),
        AppGateDecision.maintenance,
      );
      expect(config.maintenanceMessage(isArabic: true), 'Back soon');
      expect(config.maintenanceMessage(isArabic: false), 'Back soon');
    });

    test('RC defaults parsing is tolerant', () {
      final AppRemoteConfig parsed =
          AppRemoteConfig.fromValues(<String, Object?>{
            'latest_version': '2.0.0',
            'min_supported_version': '',
            'force_update': 'true',
            'maintenance_mode': 0,
            'maintenance_message_ar': 'قريبًا',
          });
      expect(parsed.latestVersion, '2.0.0');
      expect(parsed.minSupportedVersion, appVersion);
      expect(parsed.forceUpdate, isTrue);
      expect(parsed.maintenanceMode, isFalse);
      expect(parsed.maintenanceMessageAr, 'قريبًا');
      final AppRemoteConfig empty = AppRemoteConfig.fromValues(
        const <String, Object?>{},
      );
      expect(empty.latestVersion, appVersion);
      expect(appGateDecision(config: empty), AppGateDecision.none);
    });
  });

  group('admin cubit guard', () {
    test('non-admin is denied and no data loads', () async {
      final _FakeAdminRepo repo = _FakeAdminRepo(allowed: false);
      final AdminCubit cubit = AdminCubit(repo);
      await cubit.start(userId: 'u1');
      expect(cubit.state.status, AdminStatus.denied);
      expect(repo.productsCalls, 0);
      await cubit.close();
    });

    test('admin loads all sections', () async {
      final _FakeAdminRepo repo = _FakeAdminRepo(allowed: true);
      final AdminCubit cubit = AdminCubit(repo);
      await cubit.start(userId: 'u1');
      expect(cubit.state.status, AdminStatus.ready);
      expect(cubit.state.products, hasLength(1));
      expect(cubit.state.coupons, hasLength(1));
      await cubit.close();
    });
  });
}

class _FakeDatabase implements DatabaseServices {
  _FakeDatabase({this.orders = const [], this.userDoc});

  final List<Map<String, dynamic>> orders;
  final Map<String, dynamic>? userDoc;
  final List<Map<String, dynamic>> updates = <Map<String, dynamic>>[];

  @override
  Future<dynamic> getData({
    required String path,
    String? documentID,
    Map<String, dynamic>? query,
  }) async {
    if (documentID != null) return userDoc;
    if (query != null && query['field'] == 'orderId') {
      return orders
          .where((Map<String, dynamic> o) => o['orderId'] == query['isEqualTo'])
          .toList();
    }
    return <Map<String, dynamic>>[];
  }

  @override
  Future<bool> updateWhere({
    required String path,
    required String field,
    required Object isEqualTo,
    required Map<String, dynamic> data,
  }) async {
    updates.add(data);
    return true;
  }

  @override
  Future<void> addData({
    required String path,
    required Map<String, dynamic> data,
    String? documentID,
  }) async {}

  @override
  Future<bool> checkIfDocumentExists({
    required String path,
    required String documentID,
  }) async => false;

  @override
  Future<void> deleteData({
    required String path,
    required String documentID,
  }) async {}

  @override
  Future<void> updateData({
    required String path,
    required Map<String, dynamic> data,
    required String documentID,
  }) async {}

  @override
  Stream<List<Map<String, dynamic>>> watchWhere({
    required String path,
    required String field,
    required Object isEqualTo,
  }) => const Stream<List<Map<String, dynamic>>>.empty();

  @override
  Future<void> addReviewToProduct(
    String productId,
    Map<String, dynamic> reviewData,
  ) async {}
}

class _FakeAdminRepo implements AdminRepo {
  _FakeAdminRepo({required this.allowed});

  final bool allowed;
  int productsCalls = 0;

  @override
  Future<bool> checkIsAdmin({
    required String userId,
    String? email,
    bool cachedIsAdmin = false,
  }) async => allowed;

  @override
  Future<Either<Failure, List<ProductEntity>>> getProducts() async {
    productsCalls++;
    return right(<ProductEntity>[
      const ProductEntity(
        name: 'Mango',
        id: 'mango-1',
        code: 'mango-1',
        description: '',
        price: 80,
        isFeaturedItem: false,
        expiryMonth: 0,
        numberOfCalories: 0,
        uintAmount: 1,
        reviews: [],
      ),
    ]);
  }

  @override
  Future<Either<Failure, List<OrderPreviewEntity>>> getAllOrders() async =>
      right(const <OrderPreviewEntity>[]);

  @override
  Future<Either<Failure, List<Coupon>>> getCoupons() async =>
      right(const <Coupon>[Coupon(code: 'FRESH10', percentOff: 10)]);

  @override
  Future<Either<Failure, List<WeeklyBasket>>> getBaskets() async =>
      right(const <WeeklyBasket>[]);

  @override
  Future<Either<Failure, void>> saveProduct(
    ProductEntity product, {
    required bool isNew,
  }) async => right(null);

  @override
  Future<Either<Failure, void>> deleteProduct(ProductEntity product) async =>
      right(null);

  @override
  Future<Either<Failure, void>> updateOrderStatus({
    required String orderId,
    required OrderStatus next,
  }) async => right(null);

  @override
  Future<Either<Failure, void>> saveCoupon(Coupon coupon) async => right(null);

  @override
  Future<Either<Failure, void>> deleteCoupon(String code) async => right(null);

  @override
  Future<Either<Failure, void>> saveBasket(WeeklyBasket basket) async =>
      right(null);

  @override
  Future<Either<Failure, void>> deleteBasket(String id) async => right(null);

  @override
  Future<Either<Failure, int>> seedCategories() async => right(0);

  @override
  Future<Either<Failure, List<PromoBanner>>> getBanners() async =>
      right(const <PromoBanner>[]);

  @override
  Future<Either<Failure, void>> saveBanner(PromoBanner banner) async =>
      right(null);

  @override
  Future<Either<Failure, void>> deleteBanner(String id) async => right(null);

  @override
  Future<Either<Failure, List<DeliveryZone>>> getZones() async =>
      right(const <DeliveryZone>[]);

  @override
  Future<Either<Failure, void>> saveZone(DeliveryZone zone) async =>
      right(null);

  @override
  Future<Either<Failure, void>> deleteZone(String id) async => right(null);

  @override
  Future<Either<Failure, double>> getGiftWrappingFee() async => right(0);

  @override
  Future<Either<Failure, void>> saveGiftWrappingFee(double fee) async =>
      right(null);

  @override
  Future<Either<Failure, List<AdminCustomer>>> getCustomers(
    List<OrderPreviewEntity> orders,
  ) async => right(aggregateCustomers(orders: orders));

  @override
  Future<Either<Failure, void>> updateCourier({
    required String orderId,
    required CourierInfo courier,
  }) async => right(null);

  @override
  Future<Either<Failure, void>> moderateReview({
    required ProductEntity product,
    required ReviewEntity review,
    required ReviewModeration action,
  }) async => right(null);

  @override
  Future<Either<Failure, double>> getMinOrderEgp() async => right(0);

  @override
  Future<Either<Failure, void>> saveMinOrderEgp(double value) async =>
      right(null);
}
