import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/features/notifications/presentation/views/widgets/new_notifications_widget.dart';
import 'package:fakahani/features/notifications/presentation/views/widgets/notifications_item.dart';
import 'package:fakahani/features/notifications/presentation/views/widgets/notifications_number_and_reading.dart';
import 'package:fakahani/features/notifications/presentation/views/widgets/old_notifications_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NotificationsViewBody extends StatelessWidget {
  const NotificationsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      spacing: kSpacingXLarge.h,
      children: [
        CustomPrimaryAppBar(title: context.localization.notifications),
        const Expanded(child: NewNotificationsWidget()),
        const Expanded(child: OldNotificationsWidget()),
      ],
    );
  }
}

