import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';

class BestSellingHeader extends StatelessWidget {
  const BestSellingHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          context.localization.best_selling,
          textAlign: TextAlign.right,
          style: TextStyleManager.bold16(
            context: context,
          ).copyWith(color: context.colors.onSurface),
        ),
        const Spacer(),
        GestureDetector(
          onTap: () {
            context.pushNamed(Routes.bestSellingView);
          },
          child: Text(
            context.localization.more,
            textAlign: TextAlign.center,
            style: TextStyleManager.regular13(
              context: context,
            ).copyWith(color: context.colors.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
