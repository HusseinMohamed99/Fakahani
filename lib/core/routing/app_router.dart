import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/repos/products_repo/products_repo.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/features/auth/domain/repo/auth_repo.dart';
import 'package:fakahani/features/auth/presentations/logic/signin_cubit/signin_cubit.dart';
import 'package:fakahani/features/auth/presentations/logic/signup_cubit/signup_cubit.dart';
import 'package:fakahani/features/auth/presentations/signin/signin_view.dart';
import 'package:fakahani/features/auth/presentations/signup/signup_view.dart';
import 'package:fakahani/features/best_selling/presentation/views/best_selling_view.dart';
import 'package:fakahani/features/home/presentation/views/main_view.dart';
import 'package:fakahani/features/home/presentation/views/widgets/home_view.dart';
import 'package:fakahani/features/on_boarding/presentation/views/on_boarding_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppRouters {
  Route? generateRoute(RouteSettings settings) {
// This arguments to be passed in any screen like this (arguments as ClassName)
    final arguments = settings.arguments;

    switch (settings.name) {
      case Routes.onBoardingView:
        return MaterialPageRoute(
          builder: (_) => const OnBoardingView(),
        );

      case Routes.loginView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => SigninCubit(
              getIt<AuthRepo>(),
            ),
            child: const SigninView(),
          ),
        );
      case Routes.registerView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => SignupCubit(
              getIt<AuthRepo>(),
            ),
            child: const SignupView(),
          ),
        );
      case Routes.mainView:
        return MaterialPageRoute(
          builder: (_) => const MainView(),
        );
      case Routes.homeView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => ProductsCubit(getIt.get<ProductsRepo>()),
            child: const HomeView(),
          ),
        );
      case Routes.bestSellingView:
        return MaterialPageRoute(
          builder: (_) => const BestSellingView(),
        );
    }

    return null;
  }
}
