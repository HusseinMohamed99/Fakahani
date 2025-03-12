import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/features/notifications/presentation/views/widgets/notifications_item.dart';
import 'package:fakahani/features/notifications/presentation/views/widgets/notifications_number_and_reading.dart';
import 'package:flutter/material.dart';
class NewNotificationsWidget extends StatelessWidget {
  const NewNotificationsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const NotificationsNumberAndReading(title: 'جديد', messageNumber: '2'),

        verticalSpacing(kSpacingXLarge),
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverList.separated(
                itemBuilder: (BuildContext context, int index) {
                  return const NotificationsItem();
                },
                separatorBuilder: (BuildContext context, int index) {
                  return verticalSpacing(kSpacingMedium);
                },
                itemCount: 5, // Set the desired number of notifications
              ),
            ],
          ),
        ),
      ],
    );
  }
}
