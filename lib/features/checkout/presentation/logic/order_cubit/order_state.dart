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
  final List<OrderPreviewEntity> orders;
  OrdersLoaded(this.orders);
}

class OrdersError extends OrderState {
  final String message;
  OrdersError(this.message);
}

class TrackOrderLoading extends OrderState {}

class TrackOrderLoaded extends OrderState {
  final OrderPreviewEntity order;

  TrackOrderLoaded(this.order);
}

class TrackOrderError extends OrderState {
  final String message;

  TrackOrderError(this.message);
}