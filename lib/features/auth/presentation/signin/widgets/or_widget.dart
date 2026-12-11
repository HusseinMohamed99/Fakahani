import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_divider.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:flutter/material.dart';

class OrWidget extends StatelessWidget {
  const OrWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Expanded(child: CustomDivider()),
        Text(
          context.localization.or,
          textAlign: TextAlign.center,
          style: TextStyleManager.semiBold16(
            context: context,
            color: context.colors.onSurfaceVariant,
          ),
        ).hPadding(kPaddingDefaultHorizontal),
        const Expanded(child: CustomDivider()),
      ],
    );
  }
}
