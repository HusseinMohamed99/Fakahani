import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/widgets/custom_app_bar.dart';
import 'package:fakahani/features/auth/presentations/login/widgets/signin_bloc_consumer.dart';
import 'package:flutter/material.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(context, title: context.localization.login),
      body: SigninBlocConsumer(),
    );
  }
}
