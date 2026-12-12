import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProductsHeader extends StatelessWidget {
  const ProductsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          Localizations.localeOf(context).languageCode == 'ar'
              ? 'منتجاتنا'
              : 'Our products',
          textAlign: TextAlign.right,
          style: TextStyleManager.bold16(
            context: context,
          ).copyWith(color: context.colors.onSurface),
        ),
        const Spacer(),
        IconButton(
          onPressed: () {},
          icon: SvgPicture.asset(Assets.images.swapHorizontal),
        ),
      ],
    );
  }
}
