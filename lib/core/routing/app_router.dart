import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/repos/orders_repo/orders_repo.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/share/product_share.dart';
import 'package:fakahani/features/admin/presentation/logic/admin_cubit.dart';
import 'package:fakahani/features/admin/presentation/views/admin_view.dart';
import 'package:fakahani/features/auth/domain/entities/user_entity.dart';
import 'package:fakahani/features/auth/domain/repo/auth_repo.dart';
import 'package:fakahani/features/auth/presentation/forget_password/presentation/logic/forget_password_cubit.dart';
import 'package:fakahani/features/auth/presentation/forget_password/presentation/view/forget_password_view.dart';
import 'package:fakahani/features/auth/presentation/logic/signin_cubit/signin_cubit.dart';
import 'package:fakahani/features/auth/presentation/logic/signup_cubit/signup_cubit.dart';
import 'package:fakahani/features/auth/presentation/signin/signin_view.dart';
import 'package:fakahani/features/auth/presentation/signup/signup_view.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_cubit.dart';
import 'package:fakahani/features/checkout/presentation/views/check_out_view.dart';
import 'package:fakahani/features/checkout/presentation/views/saved_addresses_view.dart';
import 'package:fakahani/features/deals/presentation/daily_deals_view.dart';
import 'package:fakahani/features/general_settings/presentation/views/about_us_view.dart';
import 'package:fakahani/features/general_settings/presentation/views/my_order_view.dart';
import 'package:fakahani/features/general_settings/presentation/views/my_wishlist_view.dart';
import 'package:fakahani/features/general_settings/presentation/views/order_details_view.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/repos/cart_repo.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/views/best_selling_view.dart';
import 'package:fakahani/features/home/presentation/views/cart_view.dart';
import 'package:fakahani/features/home/presentation/views/deep_link_product_view.dart';
import 'package:fakahani/features/home/presentation/views/main_view.dart';
import 'package:fakahani/features/home/presentation/views/products_details_view.dart';
import 'package:fakahani/features/home/presentation/views/weekly_basket_view.dart';
import 'package:fakahani/features/notifications/presentation/logic/notifications_cubit.dart';
import 'package:fakahani/features/notifications/presentation/views/notifications_view.dart';
import 'package:fakahani/features/on_boarding/presentation/views/on_boarding_view.dart';
import 'package:fakahani/features/profile/presentation/logic/profile_cubit.dart';
import 'package:fakahani/features/profile/presentation/pages/personal_profile_view.dart';
import 'package:fakahani/features/review/presentation/view/review_view.dart';
import 'package:fakahani/features/search/presentation/logic/search_cubit.dart';
import 'package:fakahani/features/search/presentation/search_view.dart';
import 'package:fakahani/features/subscription/presentation/subscription_view.dart';
import 'package:fakahani/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppRouters {
  Route? generateRoute(RouteSettings settings) {
    // This arguments to be passed
    // in any screen like this (arguments as ClassName)
    final arguments = settings.arguments;

    // Shared product deep links: fakahani://product/<CODE> or
    // .../product/<CODE> arrive as the route name.
    final deepLinkCode = ProductLinks.productCodeFrom(settings.name);
    if (deepLinkCode != null) {
      return MaterialPageRoute(
        builder: (_) => DeepLinkProductView(code: deepLinkCode),
        settings: settings,
      );
    }

    switch (settings.name) {
      case Routes.onBoardingView:
        return MaterialPageRoute(builder: (_) => const OnBoardingView());

      case Routes.loginView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => SigninCubit(getIt<AuthRepo>()),
            child: const SigninView(),
          ),
        );
      case Routes.forgotPasswordView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => ForgetPasswordCubit(getIt<AuthRepo>()),
            child: const ForgetPasswordView(),
          ),
        );
      case Routes.registerView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => SignupCubit(getIt<AuthRepo>()),
            child: const SignupView(),
          ),
        );
      case Routes.mainView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => CartCubit(getIt<CartRepo>())..fetchCart(),
            child: const MainView(),
          ),
        );
      case Routes.bestSellingView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => CartCubit(getIt<CartRepo>())..fetchCart(),
            child: const BestSellingView(),
          ),
        );
      case Routes.personalProfileView:
        return MaterialPageRoute(builder: (_) => const PersonalProfileView());
      case Routes.myOrderView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => getIt<OrderCubit>()..watchUserOrders(getUser().uId),
            child: const MyOrderView(),
          ),
        );
      case Routes.orderDetailsView:
        final order = arguments;
        if (order is! OrderPreviewEntity) {
          return MaterialPageRoute(
            builder: (_) => const OrderDetailsMissingView(),
          );
        }
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => getIt<OrderCubit>()..watchUserOrders(getUser().uId),
            child: OrderDetailsView(order: order),
          ),
        );
      case Routes.myWishlistView:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) => getIt<ProductsCubit>()..fetchWishlist(),
              ),
              BlocProvider(
                create: (context) => CartCubit(getIt<CartRepo>())..fetchCart(),
              ),
            ],
            child: const MyWishlistView(),
          ),
        );
      case Routes.savedAddressesView:
        return MaterialPageRoute(builder: (_) => const SavedAddressesView());
      case Routes.aboutUsView:
        return MaterialPageRoute(builder: (_) => const AboutUsView());
      case Routes.productDetailsView:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) => CartCubit(getIt<CartRepo>())..fetchCart(),
              ),
              BlocProvider(create: (context) => getIt<ProductsCubit>()),
            ],
            child: ProductsDetailsView(
              productEntity: arguments as ProductEntity,
            ),
          ),
        );
      case Routes.notificationView:
        return MaterialPageRoute(
          builder: (_) {
            final cubit = getIt<NotificationsCubit>();
            final userId = tryGetUserId();
            if (userId != null) cubit.ensureStarted(userId);
            return BlocProvider<NotificationsCubit>.value(
              value: cubit,
              child: const NotificationsView(),
            );
          },
        );
      case Routes.weeklyBasketView:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) => getIt<ProductsCubit>()..getHomeProducts(),
              ),
              BlocProvider(
                create: (context) => CartCubit(getIt<CartRepo>())..fetchCart(),
              ),
            ],
            child: const WeeklyBasketView(),
          ),
        );
      case Routes.cartView:
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => CartCubit(getIt<CartRepo>())..fetchCart(),
            child: Scaffold(
              appBar: AppBar(title: Text(S.of(context).cart_title)),
              body: const SafeArea(child: CartView()),
            ),
          ),
        );
      case Routes.checkoutView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => OrderCubit(getIt<OrdersRepo>()),
            child: CheckOutView(cartEntity: arguments as CartEntity),
          ),
        );
      case Routes.reviewView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => getIt<ProductsCubit>(),
            child: ReviewView(productEntity: arguments as ProductEntity),
          ),
        );
      case Routes.searchView:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (context) => getIt<SearchCubit>()),
              BlocProvider(
                create: (context) => CartCubit(getIt<CartRepo>())..fetchCart(),
              ),
              BlocProvider(create: (context) => getIt<ProductsCubit>()),
            ],
            child: const SearchPage(),
          ),
        );
      case Routes.dailyDealsView:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) => getIt<ProductsCubit>()..getHomeProducts(),
              ),
              BlocProvider(
                create: (context) => CartCubit(getIt<CartRepo>())..fetchCart(),
              ),
            ],
            child: const DailyDealsPage(),
          ),
        );
      case Routes.subscriptionView:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) => getIt<ProductsCubit>()..getHomeProducts(),
              ),
              BlocProvider(
                create: (context) => CartCubit(getIt<CartRepo>())..fetchCart(),
              ),
            ],
            child: const SubscriptionView(),
          ),
        );
      case Routes.adminView:
        // Route guard: AdminCubit.start re-checks the user
        // document's isAdmin flag before loading any data;
        // non-admins only see the denied state.
        final UserEntity? adminUser = tryGetUser();
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => getIt<AdminCubit>()
              ..start(
                userId: adminUser?.uId ?? '',
                email: adminUser?.email,
                cachedIsAdmin: adminUser?.isAdmin ?? false,
              ),
            child: const AdminView(),
          ),
        );
      case Routes.profileView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) =>
                getIt<ProfileCubit>()..getUserProfile(getUser().uId),
            child: const PersonalProfileView(),
          ),
        );
    }

    return null;
  }
}
