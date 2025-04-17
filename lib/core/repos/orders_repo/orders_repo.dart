import 'package:dartz/dartz.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';

abstract class OrdersRepo {
  Future<Either<Failure, void>> addOrder({required OrderEntity orderEntity});
  Future<Either<Failure, List<OrderPreviewEntity>>> getUserOrders(
    String userId,
  );
Future<Either<Failure, OrderPreviewEntity>> trackOrder(String orderId);
}
