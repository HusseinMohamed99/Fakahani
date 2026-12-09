import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:fakahani/bloc_observer.dart';
import 'package:fakahani/core/config/app_config.dart';
import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/notifications/push_notification_service.dart';
import 'package:fakahani/core/remote_config/remote_config_service.dart';
import 'package:fakahani/core/networking/firebase/firebase_auth_services.dart';
import 'package:fakahani/core/routing/app_router.dart';
import 'package:fakahani/fakahani_app.dart';
import 'package:fakahani/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Sentry DSN, supplied only at build/run time:
/// `--dart-define=SENTRY_DSN=...` (or the GitHub secret of
/// the same name in CI). Never hardcode a DSN in the repo.
/// Empty (the default) means Sentry stays off and the app
/// runs exactly as before.
const String sentryDsn = String.fromEnvironment('SENTRY_DSN');

const String sentryEnvironment = String.fromEnvironment(
  'SENTRY_ENVIRONMENT',
  defaultValue: 'production',
);

Future<void> main() async {
  if (sentryDsn.isEmpty) {
    await _bootstrap();
    return;
  }
  await SentryFlutter.init(
    (SentryFlutterOptions options) {
      options.dsn = sentryDsn;
      options.environment = sentryEnvironment;
    },
    appRunner: _bootstrap,
  );
}

Future<void> _bootstrap() async {
  final WidgetsBinding widgetsBinding =
      WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await initServices();

  FlutterNativeSplash.remove();
  runApp(FakahaniApp(appRouter: AppRouters()));
}

Future<void> initServices() async {
  // Firebase أولاً
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // تهيئة Google Sign-In (v7.1.1) قبل استخدامه
  await initGoogleSignIn();

  // Push receive plumbing: background handler + foreground
  // listener. Permission is NOT requested here — only after
  // the user opts in (settings toggle / notifications prompt).
  // Guarded inside the service; never blocks startup.
  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  // باقي الخدمات
  await setupGetIt();
  unawaited(getIt<PushNotificationService>().initialize());
  // Remote Config force-update / maintenance gate: fetched
  // in the background with in-code defaults; offline or
  // unconfigured never blocks startup.
  unawaited(RemoteConfigService.initialize());
  await ScreenUtil.ensureScreenSize();
  Bloc.observer = MyBlocObserver();
  await checkIfOnBoarding();
  await checkIfLoggedInUser();
}

/// تهيئة Google Sign-In مع تمرير المعرفات المناسبة لكل منصة
Future<void> initGoogleSignIn() async {
  final signIn = GoogleSignIn.instance;

  await signIn.initialize(
    // iOS/macOS: استخدم iOS CLIENT_ID من GoogleService-Info.plist (أو من --dart-define)
    clientId: Platform.isIOS && AppConfig.iosClientId.isNotEmpty
          ? AppConfig.iosClientId
          : null,

    // Android: مطلوب Web OAuth Client ID كـ serverClientId (من Google Cloud Console)
    serverClientId: Platform.isAndroid && AppConfig.webClientId.isNotEmpty
          ? AppConfig.webClientId
          : null,
  );

  // (اختياري) محاولة تسجيل صامت لتحسين تجربة المستخدم
  await signIn.attemptLightweightAuthentication();
}

Future<void> checkIfOnBoarding() async {
  final bool onBoarding = await CachingHelper.getBool(
    SharedPrefKeys.isOnBoarding,
  );
  if (!onBoarding.isNullOrEmpty()) {
    isOnBoardingView = true;
  } else {
    isOnBoardingView = false;
  }
}

Future<void> checkIfLoggedInUser() async {
  final String userToken = await CachingHelper.getSecuredString(
    SharedPrefKeys.userToken,
  );
  final isLoggedIn = FirebaseAuthServices().isLoggedIn();
  if (!userToken.isNullOrEmpty() && isLoggedIn) {
    isLoggedInUser = true;
  } else {
    isLoggedInUser = false;
  }
}
