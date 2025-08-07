import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';

abstract class OrderState {}

class OrderInitial extends OrderState {}

class AddOrderLoading extends OrderState {}

class AddOrderSuccess extends OrderState {}

class AddOrderFailure extends OrderState {
  AddOrderFailure(this.errorMessage);
  final String errorMessage;
}

class OrdersLoading extends OrderState {}

class OrdersLoaded extends OrderState {
  OrdersLoaded(this.orders);
  final List<OrderPreviewEntity> orders;
}

class OrdersError extends OrderState {
  OrdersError(this.message);
  final String message;
}

class TrackOrderLoading extends OrderState {}

class TrackOrderLoaded extends OrderState {

  TrackOrderLoaded(this.order);
  final OrderPreviewEntity order;
}

class TrackOrderError extends OrderState {

  TrackOrderError(this.message);
  final String message;
}