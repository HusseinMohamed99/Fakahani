import 'package:bloc/bloc.dart';
import 'package:fakahani/bloc_observer.dart';
import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/fakahani_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initServices();

  runApp(
    const FakahaniApp(),
  );
}

Future<void> initServices() async {
  setupGetIt();
  await ScreenUtil.ensureScreenSize();
  Bloc.observer = MyBlocObserver();
}
