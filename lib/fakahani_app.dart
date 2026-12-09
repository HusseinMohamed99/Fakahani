import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/adaptive/adaptive_layout.dart';
import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/preferences/app_preferences_cubit.dart';
import 'package:fakahani/core/preferences/app_preferences_state.dart';
import 'package:fakahani/core/remote_config/app_gate_view.dart';
import 'package:fakahani/core/routing/app_router.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/theming_manager.dart';
import 'package:fakahani/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FakahaniApp extends StatelessWidget {
  const FakahaniApp({super.key, required this.appRouter});

  final AppRouters appRouter;

  /// The DI-registered preferences cubit when bootstrap ran;
  /// a standalone one otherwise (e.g. widget tests), cached so
  /// rebuilds never recreate it.
  static AppPreferencesCubit? _fallbackCubit;

  static AppPreferencesCubit _preferencesCubit() {
    if (getIt.isRegistered<AppPreferencesCubit>()) {
      return getIt<AppPreferencesCubit>();
    }
    return _fallbackCubit ??= AppPreferencesCubit();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppPreferencesCubit>.value(
      value: _preferencesCubit(),
      child: AdaptiveLayout(
        mobileLayout: (context) => ScreenUtilInit(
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
              child: BlocBuilder<AppPreferencesCubit, AppPreferencesState>(
                builder: (context, preferences) {
                  return MaterialApp(
                    theme: ThemingManager.light(),
                    darkTheme: ThemingManager.dark(),
                    themeMode: preferences.themeMode,
                    locale: preferences.locale,
                    debugShowCheckedModeBanner: false,
                    localizationsDelegates: const [
                      S.delegate,
                      GlobalMaterialLocalizations.delegate,
                      GlobalWidgetsLocalizations.delegate,
                      GlobalCupertinoLocalizations.delegate,
                    ],
                    supportedLocales: S.delegate.supportedLocales,
                    onGenerateRoute: appRouter.generateRoute,
                    // Remote Config force-update / maintenance
                    // gate; defaults never block the app.
                    builder: (context, child) =>
                        AppGateView(child: child ?? const SizedBox.shrink()),
                    title: 'Fakahani',
                    initialRoute: getInitialRoute(),
                  );
                },
              ),
            );
          },
        ),
        tabletLayout: (context) =>
            const Center(child: Text('Tablet Layout')),
        desktopLayout: (context) =>
            const Center(child: Text('Desktop Layout')),
      ),
    );
  }

  String getInitialRoute() {
    return isOnBoardingView
        ? (isLoggedInUser ? Routes.mainView : Routes.loginView)
        : Routes.onBoardingView;
  }
}
