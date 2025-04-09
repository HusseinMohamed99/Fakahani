import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/custom_secondary_app_bar.dart';
import 'package:fakahani/features/profile/presentation/logic/profile_cubit.dart';
import 'package:fakahani/features/profile/presentation/logic/profile_state.dart';
import 'package:fakahani/features/profile/presentation/pages/widgets/personal_profile_view_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PersonalProfileView extends StatefulWidget {
  const PersonalProfileView({super.key});

  @override
  State<PersonalProfileView> createState() => _PersonalProfileViewState();
}

class _PersonalProfileViewState extends State<PersonalProfileView> {
  late final TextEditingController nameController;
  late final TextEditingController emailController;
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customSecondaryAppBar(
        context,
        title: context.localization.personal_account,
      ),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state is ProfileError) {
            context.showSnackBar(state.message);
          }
        },
        builder: (context, state) {
          if (state is ProfileLoading) {
            return const Center(child: CircularProgressIndicator());
          }
      
          if (state is ProfileLoaded) {
            final user = state.user;
            nameController = TextEditingController(text: user.name);
            emailController = TextEditingController(text: user.email);
      
            return PersonalProfileViewBody(
              nameController: nameController,
              emailController: emailController,
              newPasswordController: newPasswordController,
              confirmPasswordController: confirmPasswordController,
              user: user,
            );
          }
      
          return const Center(child: Text('No profile data.'));
        },
      ).allPadding(vPadding:kPaddingDefaultVertical , hPadding: kPaddingDefaultHorizontal ),
    );
  }
}
