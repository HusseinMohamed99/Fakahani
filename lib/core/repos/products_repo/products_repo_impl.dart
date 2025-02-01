import 'package:dartz/dartz.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/repos/products_repo/products_repo.dart';

class ProductsRepoImpl extends ProductsRepo {
  ProductsRepoImpl(this.databaseServices);

  final DatabaseServices databaseServices;
  @override
  Future<Either<Failure, List<ProductEntity>>> getBestSellingProducts() {
    // TODO: implement getBestSellingProducts
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getProducts() {
    // TODO: implement getProducts
    throw UnimplementedError();
  }
}
