import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/widgets/custom_secondary_app_bar.dart';
import 'package:flutter/material.dart';

class PersonalProfileView extends StatelessWidget {
  const PersonalProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customSecondaryAppBar(
        context,
        title: context.localization.my_account,
      ),
    );
  }
}
