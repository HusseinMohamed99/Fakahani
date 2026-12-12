import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/networking/firebase/firebase_auth_services.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/theming_manager.dart';
import 'package:fakahani/core/widgets/app_section_header.dart';
import 'package:fakahani/core/widgets/app_snackbar.dart';
import 'package:fakahani/core/widgets/storefront_product_card.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/home/domain/repos/cart_repo.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/home_cubit/home_cubit.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_view_body.dart';
import 'package:fakahani/features/home/presentation/views/widgets/products_header.dart';
import 'package:fakahani/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ProductEntity _product(String name) => ProductEntity(
  name: name,
  nameEn: name,
  id: name,
  code: name,
  description: 'Fresh',
  price: 90,
  isFeaturedItem: false,
  expiryMonth: 0,
  numberOfCalories: 0,
  uintAmount: 1,
  reviews: const [],
);

class _FakeCartRepo implements CartRepo {
  @override
  Future<void> addProductToCart(ProductEntity p) async {}
  @override
  Future<void> addCartItem(CartItemEntity i) async {}
  @override
  Future<void> removeProductFromCart(CartItemEntity i) async {}
  @override
  Future<CartEntity> getCart() async => CartEntity([]);
  @override
  Future<void> clearCart() async {}
  @override
  Future<void> updateCartItemQuantity(CartItemEntity i) async {}
  @override
  Future<void> saveCart(CartEntity c) async {}
}

class _FakeAuth implements FirebaseAuthServices {
  bool needsRecent = false;
  final List<String> calls = [];

  @override
  bool isLoggedIn() => true;
  @override
  String? get currentUserId => 'uid-1';
  @override
  String? get currentUserEmail => 'qa@example.com';
  @override
  bool get authNeedsRecentLogin => needsRecent;
  @override
  Future<void> reauthenticateWithPassword(String password) async {
    calls.add('reauth');
    needsRecent = false;
  }

  @override
  Future deleteUserAccount() async => calls.add('authDelete');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _FakeDb implements DatabaseServices, TransactionalDatabaseServices {
  final List<String> calls;
  _FakeDb(this.calls);

  @override
  Future<void> deleteUserDocumentTree(String userId) async =>
      calls.add('firestoreDelete');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Widget _host(Widget child, {Locale locale = const Locale('en')}) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
      theme: ThemingManager.light(),
      locale: locale,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await CachingHelper.init();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async => null,
        );
  });

  testWidgets('CART-01 cart with items, shared cart and recipes renders', (
    tester,
  ) async {
    final cubit = CartCubit(_FakeCartRepo());
    addTearDown(cubit.close);
    cubit.cartEntity = CartEntity([
      CartItemEntity(productEntity: _product('Mango'), quantity: 2),
    ]);
    await tester.pumpWidget(
      _host(
        BlocProvider<CartCubit>.value(
          value: cubit,
          child: const CartViewBody(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Mango'), findsWidgets);
    // Scroll the shared-cart / recipes sections into view.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('family cart'), findsWidgets);
  });

  testWidgets('PRODUCTS-01 heading localized in English light', (tester) async {
    await tester.pumpWidget(_host(const ProductsHeader()));
    await tester.pumpAndSettle();
    expect(find.text('Our products'), findsOneWidget);
    expect(find.text('منتجاتنا'), findsNothing);
  });

  testWidgets('PRODUCTS-01 section title uses readable onSurface', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const AppSectionHeader(title: 'Top Products')),
    );
    await tester.pumpAndSettle();
    final text = tester.widget<Text>(find.text('Top Products'));
    expect(text.style?.color, AppColors.light.onSurface);
  });

  testWidgets('DETAILS-01 legacy 1g shows per-kg only on card', (tester) async {
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 180,
          height: 320,
          child: StorefrontProductCard(product: _product('Blueberry')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('1 g'), findsNothing);
    expect(find.textContaining('KiLo'), findsWidgets);
    // Single unit label only: never "/ Kilo" plus "per kg" together.
    expect(find.textContaining('per kg'), findsNothing);
  });

  testWidgets('SNACKBAR-01 details clearance sits above sticky CTA', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: ThemingManager.light(),
          locale: const Locale('en'),
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => AppSnackbar.success(
                    context,
                    'Added',
                    bottomClearance: 102,
                  ),
                  child: const Text('add'),
                ),
              ),
            ),
            bottomNavigationBar: const SizedBox(
              height: 102,
              child: Center(child: Text('quantity and add to cart')),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('add'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final snackBottom = tester.getBottomLeft(find.text('Added')).dy;
    final ctaTop = tester.getTopLeft(find.text('quantity and add to cart')).dy;
    expect(snackBottom, lessThan(ctaTop));
  });

  group('ACCOUNT-01 deletion order', () {
    test('needs recent login: nothing deleted, asks password', () async {
      final auth = _FakeAuth()..needsRecent = true;
      final cubit = HomeCubit(auth, databaseServices: _FakeDb(auth.calls));
      addTearDown(cubit.close);
      final result = await cubit.deleteAccount();
      expect(result, DeleteAccountResult.needsPassword);
      expect(auth.calls, isEmpty);
    });

    test('with password: reauth, then Firestore, then Auth', () async {
      final auth = _FakeAuth()..needsRecent = true;
      final cubit = HomeCubit(auth, databaseServices: _FakeDb(auth.calls));
      addTearDown(cubit.close);
      final result = await cubit.deleteAccount(password: 'secret');
      expect(result, DeleteAccountResult.success);
      expect(auth.calls, ['reauth', 'firestoreDelete', 'authDelete']);
    });

    test('recent login: Firestore then Auth, no reauth', () async {
      final auth = _FakeAuth();
      final cubit = HomeCubit(auth, databaseServices: _FakeDb(auth.calls));
      addTearDown(cubit.close);
      final result = await cubit.deleteAccount();
      expect(result, DeleteAccountResult.success);
      expect(auth.calls, ['firestoreDelete', 'authDelete']);
    });
  });
}
