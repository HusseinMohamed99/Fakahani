import 'package:bloc/bloc.dart';
import 'package:fakahani/core/entities/product_entity.dart';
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
      (failure) => emit(ProductsError(failure.message)),
      (products) => emit(ProductsSuccess(products)),
    );
  }

  Future<void> getBestSellingProducts() async {
    emit(ProductsLoading());
    final result = await productsRepo.getBestSellingProducts();

    result.fold(
      (failure) => emit(ProductsError(failure.message)),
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

  void toggleFavorite(ProductEntity product) async {
    final updatedProduct = product.copyWith(isFavorite: !product.isFavorite);

    // تحديث واجهة المستخدم مباشرة بدون getProducts
    if (state is ProductsSuccess) {
      final updatedProductsList =
          (state as ProductsSuccess).products.map((prod) {
            return prod.id == updatedProduct.id ? updatedProduct : prod;
          }).toList();

      emit(ProductsSuccess(updatedProductsList));
    }
    try {
      await productsRepo.updateFavoriteStatus(
        productId: updatedProduct.id,
        isFavorite: updatedProduct.isFavorite,
      );
    } catch (e) {
      // رجّع الحالة القديمة لأن التحديث فشل
      if (state is ProductsSuccess) {
        final revertedList =
            (state as ProductsSuccess).products.map((prod) {
              return prod.id == updatedProduct.id
                  ? product // الحالة الأصلية
                  : prod;
            }).toList();

        emit(ProductsSuccess(revertedList));
      }

      emit(ProductsError('فشل تحديث المفضلة'));
    }
  }
  Future<void> fetchWishlist() async {
  emit(ProductsLoading());
  final result = await productsRepo.getWishlist();

  result.fold(
    (failure) => emit(ProductsError(failure.message)),
    (wishlist) => emit(ProductsSuccess(wishlist)),
  );
}

}
