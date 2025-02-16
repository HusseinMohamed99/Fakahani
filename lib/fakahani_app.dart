import 'package:fakahani/core/helpers/adaptive/adaptive_layout.dart';
import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/routing/app_router.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/app_theming/light_theming.dart';
import 'package:fakahani/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FakahaniApp extends StatelessWidget {
  const FakahaniApp({super.key, required this.appRouter});

  final AppRouters appRouter;

  @override
  Widget build(BuildContext context) {
    // final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

    return AdaptiveLayout(
      mobileLayout:
          (context) => ScreenUtilInit(
            designSize: const Size(375, 812),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (_, child) {
              SystemChrome.setPreferredOrientations([
                DeviceOrientation.portraitUp,
                DeviceOrientation.portraitDown,
              ]);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.0)),
                child: MaterialApp(
                  theme: buildLightTheming(),
                  locale: const Locale('ar'),
                  debugShowCheckedModeBanner: false,
                  localizationsDelegates: const [
                    S.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  supportedLocales: S.delegate.supportedLocales,
                  // Using "navigatorKey.currentState?.pushNamed(route, arguments: arguments);"
                  // navigatorKey: navigatorKey,
                  onGenerateRoute: appRouter.generateRoute,
                  title: 'Fakahani',
                  initialRoute: getInitialRoute(),
                ),
              );
            },
          ),
      tabletLayout: (context) => const Center(child: Text('Tablet Layout')),
      desktopLayout: (context) => const Center(child: Text('Desktop Layout')),
    );
  }

  String getInitialRoute() {
    return isOnBoardingView
        ? (isLoggedInUser ? Routes.mainView : Routes.loginView)
        : Routes.onBoardingView;
  }
}
