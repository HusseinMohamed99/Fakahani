import 'package:fakahani/core/widgets/custom_app_bar.dart';
import 'package:fakahani/features/auth/register/presentation/view/widgets/register_view_body.dart';
import 'package:flutter/material.dart';

class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(context, title: 'حساب جديد'),
      body: const RegisterViewBody(),
    );
  }
}
