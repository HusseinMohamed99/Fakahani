import 'package:bloc/bloc.dart';
import 'package:fakahani/bloc_observer.dart';
import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/networking/firebase/firebase_auth_services.dart';
import 'package:fakahani/core/routing/app_router.dart';
import 'package:fakahani/fakahani_app.dart';
import 'package:fakahani/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() async {
  final WidgetsBinding widgetsBinding =
      WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  await initServices();
   await dotenv.load(fileName: '.env');
       
  FlutterNativeSplash.remove();

  runApp(FakahaniApp(appRouter: AppRouters()));
}

Future<void> initServices() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await setupGetIt();
  await ScreenUtil.ensureScreenSize();
  Bloc.observer = MyBlocObserver();
  await checkIfOnBoarding();
  await checkIfLoggedInUser();
}

checkIfOnBoarding() async {
  final bool onBoarding = await CachingHelper.getBool(
    SharedPrefKeys.isOnBoarding,
  );
  if (!onBoarding.isNullOrEmpty()) {
    isOnBoardingView = true;
  } else {
    isOnBoardingView = false;
  }
}

checkIfLoggedInUser() async {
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
