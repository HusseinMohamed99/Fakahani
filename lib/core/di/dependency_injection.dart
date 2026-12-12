import 'dart:async';

import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/notifications/push_notification_service.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/networking/firebase/firebase_auth_services.dart';
import 'package:fakahani/core/networking/firebase/firestore_services.dart';
import 'package:fakahani/core/preferences/app_preferences_cubit.dart';
import 'package:fakahani/core/repos/orders_repo/orders_repo.dart';
import 'package:fakahani/core/repos/orders_repo/orders_repo_impl.dart';
import 'package:fakahani/core/repos/products_repo/products_repo.dart';
import 'package:fakahani/core/repos/products_repo/products_repo_impl.dart';
import 'package:fakahani/features/admin/data/admin_repo_impl.dart';
import 'package:fakahani/features/admin/domain/admin_repo.dart';
import 'package:fakahani/features/admin/presentation/logic/admin_cubit.dart';
import 'package:fakahani/features/auth/data/repos/auth_repo_impl.dart';
import 'package:fakahani/features/auth/domain/repo/auth_repo.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_cubit.dart';
import 'package:fakahani/features/home/data/repos/cart_repo_impl.dart';
import 'package:fakahani/features/home/domain/repos/cart_repo.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/notifications/data/notifications_read_store.dart';
import 'package:fakahani/features/notifications/data/stock_alert_store.dart';
import 'package:fakahani/features/storefront/data/storefront_store.dart';
import 'package:fakahani/features/notifications/presentation/logic/notifications_cubit.dart';
import 'package:fakahani/features/profile/data/repos/profile_repo_impl.dart';
import 'package:fakahani/features/profile/domain/repos/profile_repo.dart';
import 'package:fakahani/features/profile/presentation/logic/profile_cubit.dart';
import 'package:fakahani/features/search/data/repos/search_repo_impl.dart';
import 'package:fakahani/features/search/domain/repos/search_repo.dart';
import 'package:fakahani/features/search/presentation/logic/search_cubit.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

Future<void> setupGetIt() async {
  await CachingHelper.init();
  // Reads the initialized cache synchronously: no theme flash.
  getIt.registerSingleton<AppPreferencesCubit>(AppPreferencesCubit());
  getIt.registerSingleton<FirebaseAuthServices>(FirebaseAuthServices());
  getIt.registerSingleton<DatabaseServices>(FirestoreServices());
  getIt.registerSingleton<AuthRepo>(
    AuthRepoImpl(
      firebaseAuthServices: getIt<FirebaseAuthServices>(),
      databaseServices: getIt<DatabaseServices>(),
    ),
  );

  getIt.registerSingleton<ProductsRepo>(
    ProductsRepoImpl(getIt<DatabaseServices>()),
  );
  getIt.registerSingleton<OrdersRepo>(
    OrdersRepoImpl(getIt<DatabaseServices>()),
  );
  getIt.registerSingleton<AdminRepo>(AdminRepoImpl(getIt<DatabaseServices>()));
  getIt.registerFactory(() => AdminCubit(getIt<AdminRepo>()));
  getIt.registerLazySingleton<SearchRepo>(() => SearchRepoImpl(getIt()));
  getIt.registerFactory(() => SearchCubit(getIt<SearchRepo>()));
  getIt.registerSingleton<ProfileRepo>(ProfileRepoImpl(getIt()));
  getIt.registerFactory<ProfileCubit>(() => ProfileCubit(getIt<ProfileRepo>()));

  /// Repositories
  getIt.registerLazySingleton<CartRepo>(
    () => CartRepoImpl(databaseServices: getIt<DatabaseServices>()),
  );

  /// Cubits
  getIt.registerFactory(() => CartCubit(getIt<CartRepo>()));

  /// Stage 4 storefront data (banners/zones/gift fee) and
  /// back-in-stock alerts. The catalogue-load hook fires
  /// stock alerts and refreshes the notifications center.
  getIt.registerLazySingleton<StorefrontStore>(
    () => StorefrontStore(getIt<DatabaseServices>()),
  );
  getIt.registerLazySingleton<StockAlertStore>(
    () => StockAlertStore(getIt<DatabaseServices>()),
  );
  getIt.registerLazySingleton<StockAlertService>(
    () => StockAlertService(
      getIt<StockAlertStore>(),
      databaseServices: getIt<DatabaseServices>(),
      onNotificationsChanged: () {
        if (getIt.isRegistered<NotificationsCubit>()) {
          unawaited(getIt<NotificationsCubit>().refreshStockNotifications());
        }
      },
    ),
  );
  getIt.registerFactory(
    () => ProductsCubit(
      getIt<ProductsRepo>(),
      onCatalogLoaded: (catalog) =>
          getIt<StockAlertService>().checkCatalog(catalog),
    ),
  );

  getIt.registerFactory(() => OrderCubit(getIt()));

  /// Notifications: one shared cubit for the bell badge and
  /// the center; push receive plumbing (guarded, opt-in).
  getIt.registerLazySingleton<NotificationsCubit>(
    () => NotificationsCubit(
      getIt<OrdersRepo>(),
      const CachingNotificationsReadStore(),
      databaseServices: getIt<DatabaseServices>(),
      stockAlertStore: getIt<StockAlertStore>(),
    ),
  );
  getIt.registerLazySingleton<PushNotificationService>(
    () => PushNotificationService(
      databaseServices: getIt<DatabaseServices>(),
      userIdProvider: tryGetUserId,
    ),
  );
}
