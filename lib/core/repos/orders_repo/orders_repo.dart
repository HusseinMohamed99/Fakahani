import 'package:dartz/dartz.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';

abstract class OrdersRepo {
  Future<Either<Failure, void>> addOrder({required OrderEntity orderEntity});

  Future<Either<Failure, List<OrderPreviewEntity>>> getUserOrders(
    String userId,
  );

  /// Live orders for tracking + the notifications center.
  Stream<List<OrderPreviewEntity>> watchUserOrders(String userId);

  Future<Either<Failure, OrderPreviewEntity>> trackOrder(String orderId);

  /// Cancels the order if it is still before preparation.
  /// Fails (without writing) when the order is missing, belongs
  /// to someone else, or has already moved past `received`.
  Future<Either<Failure, void>> cancelOrder({
    required String orderId,
    required String userId,
  });

  /// Edits the delivery slot and/or courier note, only before
  /// preparation starts. Same guards as [cancelOrder].
  Future<Either<Failure, void>> updateOrderDelivery({
    required String orderId,
    required String userId,
    String? deliverySlotId,
    String? addressNote,
  });
}
