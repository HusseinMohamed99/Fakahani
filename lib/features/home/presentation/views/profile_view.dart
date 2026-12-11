import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/networking/firebase/firebase_auth_services.dart';
import 'package:fakahani/features/home/presentation/logic/home_cubit/home_cubit.dart';
import 'package:fakahani/features/home/presentation/views/widgets/profile_view_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// My Account tab (redesign): identity header lives in the body.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeCubit(
        getIt<FirebaseAuthServices>(),
        databaseServices: getIt<DatabaseServices>(),
      ),
      child: const ProfileViewBody(),
    );
  }
}
