import 'package:bloc/bloc.dart';
import 'package:fakahani/bloc_observer.dart';
import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/networking/cache_helper/caching_helper.dart';
import 'package:fakahani/core/routing/app_router.dart';
import 'package:fakahani/fakahani_app.dart';
import 'package:fakahani/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initServices();

  runApp(
    FakahaniApp(
      appRouter: AppRouters(),
    ),
  );
}

Future<void> initServices() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await setupGetIt();
  await ScreenUtil.ensureScreenSize();
  Bloc.observer = MyBlocObserver();
  checkIfOnBoarding();
}

checkIfOnBoarding() async {
  bool onBoarding = await CachingHelper.getBool(SharedPrefKeys.isOnBoarding);
  if (!onBoarding.isNullOrEmpty()) {
    isOnBoardingView = true;
  } else {
    isOnBoardingView = false;
  }
}
