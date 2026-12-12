import 'package:fakahani/core/entities/catalog_category.dart';
import 'package:fakahani/core/models/product_model.dart';
import 'package:dartz/dartz.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/promo_banner.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/networking/errors/failures.dart';
import 'package:fakahani/core/repos/products_repo/products_repo.dart';
import 'package:fakahani/core/theming/theming_manager.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/product_grid_skeleton.dart';
import 'package:fakahani/core/widgets/storefront_product_card.dart';
import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/core/widgets/products_grid_view.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';
import 'package:fakahani/features/home/domain/repos/cart_repo.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/views/widgets/category_chips_row.dart';
import 'package:fakahani/features/home/presentation/views/widgets/home_offers_banner.dart';
import 'package:fakahani/features/home/presentation/views/widgets/products_details_view_body.dart';
import 'package:fakahani/features/search/domain/repos/search_repo.dart';
import 'package:fakahani/features/search/presentation/logic/search_cubit.dart';
import 'package:fakahani/features/search/presentation/logic/search_state.dart';
import 'package:fakahani/features/search/presentation/widgets/search_filter_sheet.dart';
import 'package:fakahani/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

ProductEntity _product({
  String name = 'Mango',
  num price = 80,
  bool featured = false,
  bool organic = false,
  List<ReviewEntity> reviews = const [],
}) {
  return ProductEntity(
    name: name,
    id: name,
    code: name,
    description: 'Fresh and sweet',
    price: price,
    isFeaturedItem: featured,
    expiryMonth: 6,
    numberOfCalories: 60,
    uintAmount: 500,
    isOrganic: organic,
    avgRating: 4.8,
    ratingCount: 12,
    reviews: reviews,
  );
}

class _FakeCartRepo implements CartRepo {
  final List<String> calls = [];
  CartEntity cart = CartEntity([]);

  @override
  Future<void> addProductToCart(ProductEntity productEntity) async {
    calls.add('add:${productEntity.id}');
  }

  @override
  Future<void> addCartItem(CartItemEntity cartItemEntity) async {
    calls.add('add:${cartItemEntity.productEntity.id}');
    cart.addCartItem(cartItemEntity.copyWithQuantity(cartItemEntity.quantity));
  }

  @override
  Future<void> removeProductFromCart(CartItemEntity cartItemEntity) async {
    calls.add('remove:${cartItemEntity.productEntity.id}');
  }

  @override
  Future<CartEntity> getCart() async => cart;

  @override
  Future<void> clearCart() async {}

  @override
  Future<void> updateCartItemQuantity(CartItemEntity updatedItem) async {
    calls.add('qty:${updatedItem.productEntity.id}:${updatedItem.quantity}');
  }

  @override
  Future<void> saveCart(CartEntity cartEntity) async {
    cart = cartEntity;
  }
}

class _FakeProductsRepo implements ProductsRepo {
  _FakeProductsRepo(this.products);
  @override
  Future<Either<Failure, List<CatalogCategory>>> getCategories() async =>
      const Right([]);

  final List<ProductEntity> products;
  final List<String> favoriteCalls = [];

  @override
  Future<Either<Failure, List<ProductEntity>>> getProducts() async {
    return Right(products);
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getBestSellingProducts() async {
    return Right(products.reversed.toList());
  }

  @override
  Future<Either<Failure, void>> addReviewToProduct(
    String productId,
    ReviewEntity review,
  ) async {
    return const Right(null);
  }

  @override
  Future<void> updateFavoriteStatus({
    required String productId,
    required bool isFavorite,
  }) async {
    favoriteCalls.add('$productId:$isFavorite');
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getWishlist() async {
    return Right(products.where((p) => p.isFavorite).toList());
  }

  @override
  Future<Either<Failure, List<WeeklyBasket>>> getWeeklyBaskets() async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, List<PromoBanner>>> getBanners() async {
    return const Right([]);
  }
}

class _FakeSearchRepo implements SearchRepo {
  _FakeSearchRepo(this.products);

  final List<ProductEntity> products;

  @override
  Future<List<ProductEntity>> searchProducts(String query) async {
    return products
        .where((p) => p.name.toLowerCase().startsWith(query.toLowerCase()))
        .toList();
  }
}

Widget _host(Widget child, {List<BlocProvider> providers = const []}) {
  final app = MaterialApp(
    theme: ThemingManager.light(),
    locale: const Locale('en'),
    localizationsDelegates: const [
      S.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: S.delegate.supportedLocales,
    home: Scaffold(body: child),
  );
  // MultiBlocProvider asserts providers is not empty.
  if (providers.isEmpty) return app;
  return MultiBlocProvider(providers: providers, child: app);
}

void main() {
  testWidgets('English storefront prefers the English product name', (
    tester,
  ) async {
    final product = _product(
      name: 'ليمون',
    ).copyWith(nameAr: 'ليمون', nameEn: 'Lemon');
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 180,
          height: 300,
          child: StorefrontProductCard(product: product),
        ),
      ),
    );
    expect(find.text('Lemon'), findsOneWidget);
    expect(find.text('ليمون'), findsNothing);
  });

  test('order snapshots preserve both names and support old orders', () {
    final item = OrderProductModel.fromEntity(
      cartItemEntity: CartItemEntity(
        productEntity: _product(
          name: 'fruit',
        ).copyWith(nameAr: 'ليمون', nameEn: 'Lemon'),
      ),
    );
    final stored = OrderProductModel.fromJson(item.toJson());
    expect(stored.nameFor(isArabic: false), 'Lemon');
    expect(stored.nameFor(isArabic: true), 'ليمون');
    expect(
      OrderProductModel.fromJson({'name': 'fruit'}).nameFor(isArabic: true),
      'fruit',
    );
  });
  group('CategoryChipsRow', () {
    testWidgets('shows real counts and reports selection', (tester) async {
      String? selected;
      await tester.pumpWidget(
        _host(
          CategoryChipsRow(
            products: [
              _product().copyWith(categoryId: 'berries'),
              _product(),
            ],
            categories: const [CatalogCategory('berries', 'توت', 'Berries', 1)],
            selected: null,
            onSelected: (id) => selected = id,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('All · 2'), findsOneWidget);
      await tester.tap(find.text('Berries · 1'));
      expect(selected, 'berries');
    });

    testWidgets('category tiles never share a photo; All is a collage', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          CategoryChipsRow(
            products: [
              // Stone-fruit apricot is first overall (the old
              // bug: "All" borrowed this exact photo).
              _product(name: 'Apricot').copyWith(
                categoryId: 'stone',
                imageURL: 'https://img/apricot.jpg',
              ),
              _product(name: 'Orange').copyWith(
                categoryId: 'citrus',
                imageURL: 'https://img/apricot.jpg',
              ),
              _product(name: 'Lemon').copyWith(
                categoryId: 'citrus',
                imageURL: 'https://img/lemon.jpg',
              ),
              _product(name: 'Berries').copyWith(
                categoryId: 'berries',
                imageURL: 'https://img/berries.jpg',
              ),
            ],
            categories: const [
              CatalogCategory('stone', 'ذات نواة', 'Stone', 1),
              CatalogCategory('citrus', 'موالح', 'Citrus', 2),
              CatalogCategory('berries', 'توت', 'Berries', 3),
            ],
            selected: null,
            onSelected: (_) {},
          ),
        ),
      );
      await tester.pump();
      final urls = tester
          .widgetList<CustomCachedNetworkImageWidget>(
            find.byType(CustomCachedNetworkImageWidget),
          )
          .map((w) => w.imageURL)
          .toList();
      // 3 collage cells (distinct category photos) + 3 tiles.
      expect(urls.length, 6);
      expect(urls.where((u) => u == 'https://img/apricot.jpg').length, 2);
      expect(urls.toSet().length, 3);
      // Citrus skipped the duplicate and used its lemon photo.
      expect(urls, contains('https://img/lemon.jpg'));
    });

    test(
      'active category documents sort and match products by id in both languages',
      () {
        final categories = CatalogCategory.parse([
          {
            'id': 'berries',
            'nameAr': 'توت',
            'nameEn': 'Berries',
            'sortOrder': 2,
          },
          {'id': 'hidden', 'nameAr': 'مخفي', 'isActive': false},
          {
            'id': 'citrus',
            'nameAr': 'موالح',
            'nameEn': 'Citrus',
            'sortOrder': 1,
          },
        ]);
        expect(categories.map((c) => c.label('ar')), ['موالح', 'توت']);
        expect(categories.first.label('en'), 'Citrus');
        final products = [
          for (var i = 0; i < 3; i++)
            ProductModel.fromJson({
              'categoryId': 'citrus',
              'code': 'c$i',
            }).toEntity().copyWith(isFavorite: true),
          _product(),
        ];
        expect(productsInCategory(products, null), hasLength(4));
        expect(productsInCategory(products, 'citrus'), hasLength(3));
        expect(productsInCategory(products, 'berries'), isEmpty);
      },
    );
  });

  group('HomeOffersBanner', () {
    testWidgets('shows featured product with real price, no discount', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          HomeOffersBanner(
            products: [
              _product(featured: true),
              _product(name: 'Apple', price: 40),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Featured Offers'), findsOneWidget);
      expect(find.text('Mango'), findsOneWidget);
      expect(find.textContaining('80 EGP'), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);
    });

    testWidgets('renders nothing without featured products', (tester) async {
      await tester.pumpWidget(_host(HomeOffersBanner(products: [_product()])));
      await tester.pumpAndSettle();
      expect(find.text('Featured Offers'), findsNothing);
    });
  });

  group('ProductsGridView', () {
    testWidgets('add morphs into a cart-synced counter', (tester) async {
      final cartRepo = _FakeCartRepo();
      final cartCubit = CartCubit(cartRepo);
      final productsCubit = ProductsCubit(_FakeProductsRepo([]));
      addTearDown(cartCubit.close);
      addTearDown(productsCubit.close);
      await tester.pumpWidget(
        _host(
          CustomScrollView(
            slivers: [
              ProductsGridView(products: [_product()]),
            ],
          ),
          providers: [
            BlocProvider<CartCubit>.value(value: cartCubit),
            BlocProvider<ProductsCubit>.value(value: productsCubit),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Mango'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);
      expect(cartCubit.getQuantityOf(_product()), 1);
      await tester.tap(find.byIcon(Icons.remove));
      await tester.pumpAndSettle();
      expect(cartCubit.getQuantityOf(_product()), 0);
    });
  });

  group('ProductGridSkeleton', () {
    testWidgets('renders shimmer placeholder cards', (tester) async {
      await tester.pumpWidget(_host(const ProductGridSkeleton()));
      await tester.pump();
      expect(find.byType(GridView), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('SearchCubit filter/sort', () {
    test('search then filter and sort locally', () async {
      final cubit = SearchCubit(
        _FakeSearchRepo([
          _product(name: 'Apple', price: 40, organic: true),
          _product(name: 'Apricot', price: 90),
          _product(name: 'Banana', price: 30),
        ]),
      );
      addTearDown(cubit.close);
      await cubit.search('Ap');
      var state = cubit.state as SearchSuccess;
      expect(state.allResults.length, 2);
      expect(state.results.length, 2);

      cubit.updateCriteria(
        const ProductFilterCriteria(
          onlyOrganic: true,
          sort: ProductSort.priceDesc,
        ),
      );
      state = cubit.state as SearchSuccess;
      expect(state.results.map((p) => p.name), ['Apple']);

      cubit.clearFilters();
      state = cubit.state as SearchSuccess;
      expect(state.results.length, 2);

      cubit.toggleFavoriteLocally('Apple');
      state = cubit.state as SearchSuccess;
      expect(
        state.allResults.firstWhere((p) => p.id == 'Apple').isFavorite,
        isTrue,
      );
    });
  });

  group('SearchFilterSheet', () {
    testWidgets('apply reports the edited criteria', (tester) async {
      ProductFilterCriteria? applied;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (sheetContext) {
                      return SearchFilterSheet(
                        criteria: const ProductFilterCriteria(),
                        bounds: (min: 30, max: 120),
                        onApply: (criteria) => applied = criteria,
                      );
                    },
                  );
                },
                child: const Text('open filters'),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('open filters'));
      await tester.pumpAndSettle();
      final verticalSheet = find.descendant(
        of: find.byType(SearchFilterSheet),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
      expect(verticalSheet, findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Organic only'),
        100,
        scrollable: verticalSheet,
      );
      await tester.tap(find.text('Organic only'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Apply Filters'),
        100,
        scrollable: verticalSheet,
      );
      await tester.tap(find.text('Apply Filters'));
      await tester.pumpAndSettle();
      expect(applied?.onlyOrganic, isTrue);
    });
  });

  group('ProductsDetailsViewBody', () {
    testWidgets('shows info, reviews and adds chosen quantity', (tester) async {
      final cartRepo = _FakeCartRepo();
      final cartCubit = CartCubit(cartRepo);
      final productsCubit = ProductsCubit(_FakeProductsRepo([]));
      addTearDown(cartCubit.close);
      addTearDown(productsCubit.close);
      final product = _product(
        featured: true,
        organic: true,
        reviews: [
          ReviewEntity(
            id: '1',
            name: 'Sara',
            image: '',
            ratting: 5,
            date: '2026-12-01',
            reviewDescription: 'Excellent quality',
          ),
        ],
      );
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _host(
          ProductsDetailsViewBody(productEntity: product),
          providers: [
            BlocProvider<CartCubit>.value(value: cartCubit),
            BlocProvider<ProductsCubit>.value(value: productsCubit),
          ],
        ),
      );
      await tester.pumpAndSettle();
      // The hero image pushes the name below the fold.
      await tester.scrollUntilVisible(
        find.text('Mango'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Mango'), findsOneWidget);
      expect(find.textContaining('500 g'), findsWidgets);

      await tester.scrollUntilVisible(
        find.text('Excellent quality'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Sara'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Write a Review'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Write a Review'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add).last);
      await tester.pumpAndSettle();
      // Total in the add-to-cart label reflects quantity 2.
      expect(find.textContaining('160 EGP'), findsOneWidget);
      await tester.tap(find.textContaining('Add to Cart'));
      await tester.pumpAndSettle();
      expect(cartCubit.getQuantityOf(product), 2);
      expect(cartRepo.calls, contains('add:Mango'));
      // Let the confirmation snackbar expire before test end.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });
  });

  group('CartCubit.addProductWithQuantity', () {
    test('new item is created then set to the final quantity', () async {
      final repo = _FakeCartRepo();
      final cubit = CartCubit(repo);
      addTearDown(cubit.close);
      await cubit.addProductWithQuantity(_product(), 3);
      expect(cubit.getQuantityOf(_product()), 3);
      // One merged line write (product + ripeness + unit).
      expect(repo.calls, ['add:Mango']);

      await cubit.addProductWithQuantity(_product(), 2);
      expect(cubit.getQuantityOf(_product()), 5);
      expect(repo.calls.last, 'add:Mango');
    });
  });
}
