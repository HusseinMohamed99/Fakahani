import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/features/auth/login/presentation/view/login_view.dart';
import 'package:fakahani/features/auth/register/presentation/view/register_view.dart';
import 'package:fakahani/features/on_boarding/presentation/views/on_boarding_view.dart';
import 'package:flutter/material.dart';

class AppRouters {
  Route? generateRoute(RouteSettings settings) {
    // This arguments to be passed in any screen like this ( arguments as ClassName )
    final arguments = settings.arguments;

    switch (settings.name) {
      case Routes.onBoardingView:
        return MaterialPageRoute(
          builder: (_) => const OnBoardingView(),
        );
      case Routes.loginView:
        return MaterialPageRoute(
          builder: (_) => const LoginView(),
        );
      case Routes.registerView:
        return MaterialPageRoute(
          builder: (_) => const RegisterView(),
        );
    }

    return null;
  }
}
