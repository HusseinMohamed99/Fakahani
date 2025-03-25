import 'package:dartz/dartz.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';

abstract class OrdersRepo {
  Future<Either<Failure, void>> addOrder({
    required OrderEntity orderEntity,
  });
}