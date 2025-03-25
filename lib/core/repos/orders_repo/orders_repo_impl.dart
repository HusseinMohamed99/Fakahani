import 'package:dartz/dartz.dart';
import 'package:fakahani/core/helpers/constants/firebase_endpoints.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/networking/firebase/firestore_services.dart';
import 'package:fakahani/core/repos/orders_repo/orders_repo.dart';
import 'package:fakahani/features/checkout/data/model/order_model.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';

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
}
