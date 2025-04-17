import 'package:dartz/dartz.dart';
import 'package:fakahani/core/helpers/constants/firebase_endpoints.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/networking/firebase/firestore_services.dart';
import 'package:fakahani/core/repos/orders_repo/orders_repo.dart';
import 'package:fakahani/features/checkout/data/model/order_model.dart';
import 'package:fakahani/features/checkout/data/model/order_preview_model.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';

class OrdersRepoImpl implements OrdersRepo {
  OrdersRepoImpl(this.databaseServices);

  final DatabaseServices databaseServices;
  @override
  Future<Either<Failure, void>> addOrder({
    required OrderEntity orderEntity,
  }) async {
    try {
      await databaseServices.addData(
        path: FirebaseEndpoints.addOrders,
        data: OrderModel.fromEntity(orderEntity).toJson(),
      );
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<OrderPreviewEntity>>> getUserOrders(
    String userId,
  ) async {
    try {
      final result = await databaseServices.getData(
        path: 'orders',
        query: {'field': 'uId', 'isEqualTo': userId},
      );

      final orders =
          (result as List).map((e) => OrderPreviewModel.fromJson(e)).toList();

      return Right(orders);
    } catch (e) {
      return Left(ServerFailure('فشل تحميل الطلبات: $e'));
    }
  }
@override
Future<Either<Failure, OrderPreviewEntity>> trackOrder(String orderId) async {
  try {
    final data = await databaseServices.getData(
      path: 'orders',
      documentID: orderId,
    );

    if (data == null) {
      return Left(ServerFailure('الطلب غير موجود'));
    }

    final order = OrderPreviewModel.fromJson(data);

    return Right(order);
  } catch (e) {
    return Left(ServerFailure('فشل تتبع الطلب'));
  }
}

}
