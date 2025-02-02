import 'package:bloc/bloc.dart';
import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/repos/products_repo/products_repo.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this.productsRepo) : super(ProductsInitial());
  final ProductsRepo productsRepo;

  Future<void> getProducts() async {
    emit(ProductsLoading());
    var result = await productsRepo.getProducts();
    AppLogs.infoLog(result.toString());

    result.fold(
      (failure) => emit(
        ProductsError(failure.message),
      ),
      (products) => emit(ProductsSuccess(products)),
    );
  }

  Future<void> getBestSellingProducts() async {
    emit(ProductsLoading());
    final result = await productsRepo.getBestSellingProducts();
    AppLogs.infoLog(result.toString());

    result.fold(
      (failure) => emit(
        ProductsError(failure.message),
      ),
      (products) => emit(ProductsSuccess(products)),
    );
  }
}
