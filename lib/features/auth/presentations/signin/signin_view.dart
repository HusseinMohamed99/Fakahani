import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/widgets/custom_app_bar.dart';
import 'package:fakahani/features/auth/presentations/signin/widgets/signin_bloc_consumer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SigninView extends StatelessWidget {
  const SigninView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(
        context,
        onBackPress: () {
          SystemNavigator.pop();
        },
        title: context.localization.login,
      ),
      body: SigninBlocConsumer(),
    );
  }
}
