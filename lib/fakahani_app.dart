import 'package:fakahani/core/theming/style_manager/font_family.dart';
import 'package:fakahani/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'features/on_boarding/presentation/views/on_boarding_view.dart';

class FakahaniApp extends StatelessWidget {
  const FakahaniApp({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
        ]);
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.0),
          ),
          child: MaterialApp(
            theme: ThemeData(
              fontFamily: FontFamilyHelper.standardFont,
            ),
            locale: const Locale('ar'),
            debugShowCheckedModeBanner: false,

            localizationsDelegates: [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            // Using "navigatorKey.currentState?.pushNamed(route, arguments: arguments);"
            navigatorKey: navigatorKey,
            title: "Fakahani",
            home: OnBoardingView(),
          ),
        );
      },
    );
  }
}
