import 'package:bloc/bloc.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/repos/products_repo/products_repo.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';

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

  /// Home data in one load: the full catalogue drives the
  /// category chips and the featured offers banner, while the
  /// best-selling section keeps its server ordering
  /// (`sellingCount`). A best-selling failure only hides that
  /// section; a catalogue failure is a real error state.
  Future<void> getHomeProducts() async {
    emit(ProductsLoading());
    final result = await productsRepo.getProducts();
    final products = result.fold<List<ProductEntity>?>((failure) {
      emit(ProductsError(failure.message));
      return null;
    }, (products) => products);
    if (products == null) return;

    final categoryResult = await productsRepo.getCategories();
    final bestSellingResult = await productsRepo.getBestSellingProducts();
    final bestSelling = bestSellingResult.fold(
      (failure) => <ProductEntity>[],
      (products) => products,
    );
    // A baskets failure only means the fallback basket is
    // composed from the catalogue; never an error state.
    final basketsResult = await productsRepo.getWeeklyBaskets();
    final baskets = basketsResult.fold(
      (failure) => const <WeeklyBasket>[],
      (baskets) => baskets,
    );
    emit(
      HomeProductsSuccess(
        products: products,
        bestSellingProducts: bestSelling,
        baskets: baskets,
        categories: categoryResult.getOrElse(() => const []),
        categoriesFailed: categoryResult.isLeft(),
      ),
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
    _replaceProduct(updatedProduct);
    try {
      await productsRepo.updateFavoriteStatus(
        productId: updatedProduct.id,
        isFavorite: updatedProduct.isFavorite,
      );
    } catch (e) {
      // رجّع الحالة القديمة لأن التحديث فشل
      _replaceProduct(product);
      // Only surface an error state when no list is on screen
      // (details/search keep local favorite state and listen
      // for this); a visible list already reverted in place.
      if (state is! ProductsSuccess && state is! HomeProductsSuccess) {
        emit(ProductsError('فشل تحديث المفضلة'));
      }
    }
  }

  /// Swaps [replacement] into whichever success state is
  /// current, matching by product id in every held list.
  void _replaceProduct(ProductEntity replacement) {
    List<ProductEntity> swap(List<ProductEntity> products) {
      return products
          .map((prod) => prod.id == replacement.id ? replacement : prod)
          .toList();
    }

    final current = state;
    if (current is ProductsSuccess) {
      emit(ProductsSuccess(swap(current.products)));
    } else if (current is HomeProductsSuccess) {
      emit(
        HomeProductsSuccess(
          products: swap(current.products),
          bestSellingProducts: swap(current.bestSellingProducts),
          baskets: current.baskets,
          categories: current.categories,
          categoriesFailed: current.categoriesFailed,
        ),
      );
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
