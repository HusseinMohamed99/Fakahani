import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/widgets/custom_secondary_app_bar.dart';
import 'package:fakahani/features/general_settings/presentation/views/widgets/about_us_view_body.dart';
import 'package:flutter/material.dart';

class AboutUsView extends StatelessWidget {
  const AboutUsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       appBar: customSecondaryAppBar(
        context,
        title: context.localization.about_us,
      ),
      body: const AboutUsViewBody(),
    );
  }
}