import 'package:dartz/dartz.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/features/admin/domain/dashboard_stats.dart';
import 'package:fakahani/features/checkout/domain/entities/courier_info.dart';
import 'package:fakahani/core/entities/promo_banner.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/features/admin/domain/admin_repo.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_zone.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AdminStatus { initial, checkingAccess, denied, loading, ready }

/// One explicit state for the whole admin screen; lists keep
/// their last good values while an action runs or fails, so
/// a failed save never blanks the screen.
class AdminState {
  const AdminState({
    this.status = AdminStatus.initial,
    this.products = const <ProductEntity>[],
    this.orders = const <OrderPreviewEntity>[],
    this.coupons = const <Coupon>[],
    this.baskets = const <WeeklyBasket>[],
    this.banners = const <PromoBanner>[],
    this.zones = const <DeliveryZone>[],
    this.giftWrappingFee = 0,
    this.customers = const <AdminCustomer>[],
    this.minOrderEgp = 0,
    this.busy = false,
    this.errorMessage,
    this.actionSucceeded = false,
  });

  final AdminStatus status;
  final List<ProductEntity> products;
  final List<OrderPreviewEntity> orders;
  final List<Coupon> coupons;
  final List<WeeklyBasket> baskets;
  final List<PromoBanner> banners;
  final List<DeliveryZone> zones;

  /// Admin-set gift-wrapping fee (EGP), 0 = free wrapping.
  final double giftWrappingFee;

  /// Stage 5 dashboard customers (from real orders).
  final List<AdminCustomer> customers;

  /// Admin in-app minimum order, 0 = none.
  final double minOrderEgp;

  /// A save/delete/status action is in flight.
  final bool busy;

  /// Last load/action failure, shown as-is (never hidden).
  final String? errorMessage;

  /// Set by a successful action; the UI shows a confirmation
  /// and calls [AdminCubit.clearFeedback].
  final bool actionSucceeded;

  AdminState copyWith({
    AdminStatus? status,
    List<ProductEntity>? products,
    List<OrderPreviewEntity>? orders,
    List<Coupon>? coupons,
    List<WeeklyBasket>? baskets,
    List<PromoBanner>? banners,
    List<DeliveryZone>? zones,
    double? giftWrappingFee,
    List<AdminCustomer>? customers,
    double? minOrderEgp,
    bool? busy,
    String? errorMessage,
    bool clearError = false,
    bool? actionSucceeded,
  }) {
    return AdminState(
      status: status ?? this.status,
      products: products ?? this.products,
      orders: orders ?? this.orders,
      coupons: coupons ?? this.coupons,
      baskets: baskets ?? this.baskets,
      banners: banners ?? this.banners,
      zones: zones ?? this.zones,
      giftWrappingFee: giftWrappingFee ?? this.giftWrappingFee,
      customers: customers ?? this.customers,
      minOrderEgp: minOrderEgp ?? this.minOrderEgp,
      busy: busy ?? this.busy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      actionSucceeded: actionSucceeded ?? this.actionSucceeded,
    );
  }
}

class AdminCubit extends Cubit<AdminState> {
  AdminCubit(this.adminRepo) : super(const AdminState());

  final AdminRepo adminRepo;

  /// Route guard: re-checks access, then loads everything.
  /// Non-admins land on [AdminStatus.denied] and no admin
  /// data is fetched for them.
  Future<void> start({
    required String userId,
    String? email,
    bool cachedIsAdmin = false,
  }) async {
    emit(state.copyWith(status: AdminStatus.checkingAccess, clearError: true));
    final bool allowed = await adminRepo.checkIsAdmin(
      userId: userId,
      email: email,
      cachedIsAdmin: cachedIsAdmin,
    );
    if (isClosed) return;
    if (!allowed) {
      emit(state.copyWith(status: AdminStatus.denied));
      return;
    }
    await refresh();
  }

  Future<void> refresh() async {
    emit(state.copyWith(status: AdminStatus.loading, clearError: true));
    final Either<Failure, List<ProductEntity>> products = await adminRepo
        .getProducts();
    final Either<Failure, List<OrderPreviewEntity>> orders = await adminRepo
        .getAllOrders();
    final Either<Failure, List<Coupon>> coupons = await adminRepo.getCoupons();
    final Either<Failure, List<WeeklyBasket>> baskets = await adminRepo
        .getBaskets();
    final banners = await adminRepo.getBanners();
    final zones = await adminRepo.getZones();
    final giftFee = await adminRepo.getGiftWrappingFee();
    final minOrder = await adminRepo.getMinOrderEgp();
    final customers = await adminRepo.getCustomers(
      orders.getOrElse(() => state.orders),
    );
    if (isClosed) return;
    final List<String> errors = <String>[
      ...products.fold(
        (Failure f) => <String>[f.message],
        (_) => const <String>[],
      ),
      ...orders.fold(
        (Failure f) => <String>[f.message],
        (_) => const <String>[],
      ),
      ...coupons.fold(
        (Failure f) => <String>[f.message],
        (_) => const <String>[],
      ),
      ...baskets.fold(
        (Failure f) => <String>[f.message],
        (_) => const <String>[],
      ),
      ...banners.fold(
        (Failure f) => <String>[f.message],
        (_) => const <String>[],
      ),
      ...zones.fold(
        (Failure f) => <String>[f.message],
        (_) => const <String>[],
      ),
      ...giftFee.fold(
        (Failure f) => <String>[f.message],
        (_) => const <String>[],
      ),
      ...minOrder.fold(
        (Failure f) => <String>[f.message],
        (_) => const <String>[],
      ),
      ...customers.fold(
        (Failure f) => <String>[f.message],
        (_) => const <String>[],
      ),
    ];
    emit(
      state.copyWith(
        status: AdminStatus.ready,
        products: products.getOrElse(() => state.products),
        orders: orders.getOrElse(() => state.orders),
        coupons: coupons.getOrElse(() => state.coupons),
        baskets: baskets.getOrElse(() => state.baskets),
        banners: banners.getOrElse(() => state.banners),
        zones: zones.getOrElse(() => state.zones),
        giftWrappingFee: giftFee.getOrElse(() => state.giftWrappingFee),
        customers: customers.getOrElse(() => state.customers),
        minOrderEgp: minOrder.getOrElse(() => state.minOrderEgp),
        errorMessage: errors.isEmpty ? null : errors.first,
        clearError: errors.isEmpty,
      ),
    );
  }

  void clearFeedback() {
    emit(state.copyWith(clearError: true, actionSucceeded: false));
  }

  Future<void> _run(Future<Either<Failure, void>> action) async {
    emit(state.copyWith(busy: true, clearError: true, actionSucceeded: false));
    final Either<Failure, void> result = await action;
    if (isClosed) return;
    await result.fold(
      (Failure failure) async {
        emit(state.copyWith(busy: false, errorMessage: failure.message));
      },
      (_) async {
        emit(state.copyWith(busy: false, actionSucceeded: true));
        await refresh();
      },
    );
  }

  Future<void> saveProduct(ProductEntity product, {required bool isNew}) =>
      _run(adminRepo.saveProduct(product, isNew: isNew));

  Future<void> deleteProduct(ProductEntity product) =>
      _run(adminRepo.deleteProduct(product));

  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus next,
  }) => _run(adminRepo.updateOrderStatus(orderId: orderId, next: next));

  Future<void> saveCoupon(Coupon coupon) => _run(adminRepo.saveCoupon(coupon));

  Future<void> deleteCoupon(String code) => _run(adminRepo.deleteCoupon(code));

  Future<void> saveBasket(WeeklyBasket basket) =>
      _run(adminRepo.saveBasket(basket));

  Future<void> deleteBasket(String id) => _run(adminRepo.deleteBasket(id));

  Future<void> saveBanner(PromoBanner banner) =>
      _run(adminRepo.saveBanner(banner));

  Future<void> deleteBanner(String id) => _run(adminRepo.deleteBanner(id));

  Future<void> saveZone(DeliveryZone zone) => _run(adminRepo.saveZone(zone));

  Future<void> deleteZone(String id) => _run(adminRepo.deleteZone(id));

  Future<void> saveGiftWrappingFee(double fee) =>
      _run(adminRepo.saveGiftWrappingFee(fee));

  Future<void> updateCourier({
    required String orderId,
    required CourierInfo courier,
  }) => _run(adminRepo.updateCourier(orderId: orderId, courier: courier));

  Future<void> moderateReview({
    required ProductEntity product,
    required ReviewEntity review,
    required ReviewModeration action,
  }) => _run(
    adminRepo.moderateReview(product: product, review: review, action: action),
  );

  Future<void> saveMinOrderEgp(double value) =>
      _run(adminRepo.saveMinOrderEgp(value));

  /// Idempotent category seed; returns how many categories
  /// were newly added, or null on failure (error surfaced in
  /// state like every other admin action).
  Future<int?> seedCategories() async {
    emit(state.copyWith(busy: true, clearError: true, actionSucceeded: false));
    final result = await adminRepo.seedCategories();
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(state.copyWith(busy: false, errorMessage: failure.message));
        return null;
      },
      (added) {
        emit(state.copyWith(busy: false, actionSucceeded: true));
        return added;
      },
    );
  }
}
