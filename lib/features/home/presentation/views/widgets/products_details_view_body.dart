import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_item_action_button.dart';
import 'package:fakahani/features/home/presentation/views/widgets/product_info_display.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductsDetailsViewBody extends StatelessWidget {
  const ProductsDetailsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: CustomCachedNetworkImageWidget(
            imageURL: '',
            height: context.height * 0.3,
            fit: BoxFit.fitWidth,
          ),
        ),
        const SliverToBoxAdapter(child: ProductInfoDisplay()),
      ],
    ).allPadding(
      vPadding: kPaddingDefaultVertical.h,

      hPadding: kPaddingDefaultHorizontal.w,
    );
  }
}
