import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/features/general_settings/presentation/views/widgets/my_order_item.dart';
import 'package:fakahani/features/general_settings/presentation/views/widgets/my_orders_list_view.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MyOrdersViewBody extends StatelessWidget {
  const MyOrdersViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomScrollView(
      slivers: [
        MyOrdersListView(),
      ],
    ).allPadding(
      vPadding: kPaddingDefaultVertical.h,
      hPadding: kPaddingDefaultHorizontal.w,
    );
  }
}
