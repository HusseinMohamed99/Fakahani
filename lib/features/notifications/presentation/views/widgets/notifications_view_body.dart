import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/features/notifications/presentation/views/widgets/notifications_item.dart';
import 'package:fakahani/features/notifications/presentation/views/widgets/notifications_number_and_reading.dart';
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
