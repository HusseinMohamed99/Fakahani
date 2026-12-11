import 'package:fakahani/features/auth/presentation/signup/widgets/signup_bloc_consumer.dart';
import 'package:flutter/material.dart';

/// Signup screen (redesign): same hero shell as login.
class SignupView extends StatelessWidget {
  const SignupView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SignupBlocConsumer());
  }
}
