import 'dart:async';

import 'package:fakahani/core/repos/orders_repo/orders_repo.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderCubit extends Cubit<OrderState> {
  OrderCubit(this.ordersRepo) : super(OrderInitial());

  final OrdersRepo ordersRepo;
  StreamSubscription<dynamic>? _ordersSubscription;

  Future<void> addOrder({required OrderEntity orderEntity}) async {
    emit(AddOrderLoading());
    final result = await ordersRepo.addOrder(orderEntity: orderEntity);
    if (isClosed) return;
    result.fold(
      (failure) => emit(AddOrderFailure(failure.message)),
      (success) => emit(AddOrderSuccess()),
    );
  }

  Future<void> fetchUserOrders(String userId) async {
    emit(OrdersLoading());
    final result = await ordersRepo.getUserOrders(userId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(OrdersError(failure.message)),
      (orders) => emit(OrdersLoaded(orders)),
    );
  }

  /// Live tracking: status changes stream in from Firestore.
  /// Falls back to an error state (with retry in the UI) when
  /// the stream fails, e.g. offline or no Firebase.
  void watchUserOrders(String userId) {
    emit(OrdersLoading());
    _ordersSubscription?.cancel();
    _ordersSubscription = ordersRepo
        .watchUserOrders(userId)
        .listen(
          (orders) {
            if (!isClosed) emit(OrdersLoaded(orders));
          },
          onError: (Object error) {
            if (!isClosed) emit(OrdersError(error.toString()));
          },
        );
  }

  Future<void> trackOrder(String orderId) async {
    emit(OrdersLoading());
    final result = await ordersRepo.trackOrder(orderId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(OrdersError(failure.message)),
      (order) => emit(OrdersLoaded([order])),
    );
  }

  /// Returns whether the cancellation was written. The live
  /// stream (or a refetch by the caller) refreshes the UI.
  Future<bool> cancelOrder({
    required String orderId,
    required String userId,
  }) async {
    final result = await ordersRepo.cancelOrder(
      orderId: orderId,
      userId: userId,
    );
    return result.isRight();
  }

  Future<bool> updateOrderDelivery({
    required String orderId,
    required String userId,
    String? deliverySlotId,
    String? addressNote,
  }) async {
    final result = await ordersRepo.updateOrderDelivery(
      orderId: orderId,
      userId: userId,
      deliverySlotId: deliverySlotId,
      addressNote: addressNote,
    );
    return result.isRight();
  }

  @override
  Future<void> close() async {
    await _ordersSubscription?.cancel();
    return super.close();
  }
}
