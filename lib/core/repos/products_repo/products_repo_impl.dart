import 'package:dartz/dartz.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/constants/firebase_endpoints.dart';
import 'package:fakahani/core/helpers/constants/firebase_keys.dart';
import 'package:fakahani/core/models/product_model.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/repos/products_repo/products_repo.dart';

class ProductsRepoImpl extends ProductsRepo {
  ProductsRepoImpl(this.databaseServices);

  final DatabaseServices databaseServices;
  @override
  Future<Either<Failure, List<ProductEntity>>> getBestSellingProducts() async {
    try {
      final data = await databaseServices.getData(
        path: FirebaseEndpoints.getProducts,
        query: {
          FirebaseKeys.limit: 10,
          FirebaseKeys.orderBy: 'sellingCount',
          FirebaseKeys.descending: true,
        },
      ) as List<Map<String, dynamic>>;
      final List<ProductEntity> products =
          data.map((e) => ProductModel.fromJson(e).toEntity()).toList();
      return right(products);
    } catch (e) {
      return left(ServerFailure('Error: $e'));
    }
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getProducts() async {
    try {
      final data = await databaseServices.getData(
        path: FirebaseEndpoints.getProducts,
        query: {},
      ) as List<Map<String, dynamic>>;
      final List<ProductModel> products = data.map(ProductModel.fromJson).toList();
      final List<ProductEntity> productsEntity =
          products.map((e) => e.toEntity()).toList();
      return right(productsEntity);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }
}
