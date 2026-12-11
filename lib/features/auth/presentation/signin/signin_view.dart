import 'package:fakahani/features/auth/presentation/signin/widgets/signin_bloc_consumer.dart';
import 'package:flutter/material.dart';

/// Login screen (redesign): the hero shell lives in the body so
/// login/signup share one identity; no plain app bar.
class SigninView extends StatelessWidget {
  const SigninView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SigninBlocConsumer());
  }
}
