import 'package:fakahani/core/repos/orders_repo/orders_repo.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderCubit extends Cubit<OrderState> {
  OrderCubit(this.ordersRepo) : super(OrderInitial());
  final OrdersRepo ordersRepo;

  Future<void> addOrder({required OrderEntity orderEntity}) async {
    emit(AddOrderLoading());
    final result = await ordersRepo.addOrder(orderEntity: orderEntity);
    result.fold(
      (failure) => emit(AddOrderFailure(failure.message)),
      (success) => emit(AddOrderSuccess()),
    );
  }
   Future<void> fetchUserOrders(String userId) async {
    emit(OrdersLoading());

    final result = await ordersRepo.getUserOrders(userId);

    result.fold(
      (failure) => emit(OrdersError(failure.message)),
      (orders) => emit(OrdersLoaded(orders)),
    );
  }
Future<void> trackOrder(String orderId) async {
  emit(OrdersLoading());

  final result = await ordersRepo.trackOrder(orderId);

  result.fold(
    (failure) => emit(OrdersError(failure.message)),
    (order) => emit(OrdersLoaded([order])),
  );
}
}
