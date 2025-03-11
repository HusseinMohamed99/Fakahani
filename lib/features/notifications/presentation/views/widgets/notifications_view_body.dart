import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NotificationsViewBody extends StatelessWidget {
  const NotificationsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: CustomPrimaryAppBar(title: context.localization.notifications),
        ),
        SliverToBoxAdapter(child: verticalSpacing(kSpacingXLarge)),
        const SliverToBoxAdapter(child: NotificationsNumberAndReading()),
        SliverToBoxAdapter(child: verticalSpacing(kSpacingXLarge)),
         SliverList.separated(
          itemBuilder:
            (BuildContext context, int index) {
              return const NotificationsItem();
            },
            separatorBuilder: (BuildContext context, int index) {
              return verticalSpacing(kSpacingMedium);
            },
            itemCount: 5, // Set the desired number of notifications
          
        ),
      ],
    );
  }
}

class NotificationsNumberAndReading extends StatelessWidget {
  const NotificationsNumberAndReading({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Text(
              'جديد',
              textAlign: TextAlign.right,
              style: TextStyleManager.bold16(
                context: context,
                color: ColorManager.darkBlack,
              ),
            ),
            Container(
              width: 22.w,
              height: 22.h,
              decoration: const ShapeDecoration(
                color: Color(0xFFEBF9F1),
                shape: OvalBorder(),
              ),
              child: FittedBox(
                child: Text(
                  '2',
                  textAlign: TextAlign.right,
                  style: TextStyleManager.bold13(
                    context: context,
                    color: ColorManager.primaryGreen,
                  ),
                ),
              ),
            ),
          ],
        ),
        Text(
          'تحديد الكل مقروء',
          textAlign: TextAlign.center,
          style: TextStyleManager.regular13(
            context: context,
            color: ColorManager.greyishBlue,
          ),
        ),
      ],
    );
  }
}

class NotificationsItem extends StatelessWidget {
  const NotificationsItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 13,
      children: [
        Container(
          width: 59.w,
          height: 59.h,
          decoration: const ShapeDecoration(
            color: Color(0xFFEBF9F1),
            shape: OvalBorder(),
          ),
          child: const CustomCachedNetworkImageWidget(imageURL: ''),
        ),
        const Expanded(
      
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'خصم',
                  style: TextStyle(
                    color: Color(0xFF313131),
                    fontSize: 13,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                    height: 1.70,
                  ),
                ),
                TextSpan(
                  text: ' ',
                  style: TextStyle(
                    color: Color(0xFF313131),
                    fontSize: 16,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                    height: 1.40,
                  ),
                ),
                TextSpan(
                  text: '50%',
                  style: TextStyle(
                    color: Color(0xFFEB5757),
                    fontSize: 16,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                    height: 1.40,
                  ),
                ),
                TextSpan(
                  text: ' علي اسعار الفواكه بمناسبه العيد',
                  style: TextStyle(
                    color: Color(0xFF313131),
                    fontSize: 13,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                    height: 1.70,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.right,
          ),
        ),

        const Text(
          '9 صباحا',
          textAlign: TextAlign.right,
          style: TextStyle(
            color: Color(0xFF949D9E),
            fontSize: 13,
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w400,
            height: 1.60,
          ),
        ),
      ],
    );
  }
}
