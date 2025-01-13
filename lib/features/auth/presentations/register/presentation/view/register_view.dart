import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/widgets/custom_app_bar.dart';
import 'package:fakahani/features/auth/presentations/register/presentation/view/widgets/signup_bloc_consumer.dart';
import 'package:flutter/material.dart';

class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(context, title: context.localization.new_account),
      body: const SignupBlocConsumer(),
    );
  }
}
