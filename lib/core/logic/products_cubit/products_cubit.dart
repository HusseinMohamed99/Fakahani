import 'package:bloc/bloc.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/repos/products_repo/products_repo.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this.productsRepo) : super(ProductsInitial());
  final ProductsRepo productsRepo;

  Future<void> getProducts() async {
    emit(ProductsLoading());
    final result = await productsRepo.getProducts();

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

    result.fold(
      (failure) => emit(
        ProductsError(failure.message),
      ),
      (products) => emit(ProductsSuccess(products)),
    );
  }

 // إضافة المراجعة للمنتج
  Future<void> addReviewToProduct(String productId, ReviewEntity review) async {
    emit(ProductsLoading()); // إظهار حالة التحميل
    try {
      // استخدام Repositories لإضافة المراجعة للمنتج
      final result = await productsRepo.addReviewToProduct(productId, review);
      result.fold(
        (failure) => emit(ProductsError(failure.message)), // إذا كان هناك خطأ
        (_) => emit(ProductsReviewAdded()), // حالة نجاح إضافة المراجعة
      );
    } catch (e) {
      emit(ProductsError(e.toString())); // إظهار حالة الخطأ إذا حدث
    }
  }
}
