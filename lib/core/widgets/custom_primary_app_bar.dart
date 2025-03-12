import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_notifications_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomPrimaryAppBar extends StatelessWidget {
  const CustomPrimaryAppBar(
      {super.key,
      this.isLeading = true,
      this.isTrailing = true,
      required this.title,
    this.isNotifications = true,
  });
  final bool isLeading, isTrailing;
  final String title;
    final bool isNotifications;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      trailing: Visibility(
        visible: isTrailing,
        child:  CustomNotificationsWidgets(isNotifications: isNotifications,),
      ),
      leading: Visibility(
        visible: isLeading,
        child: GestureDetector(
          onTap: () {
            context.pop();
          },
          child: Icon(
            Icons.arrow_back_ios_new,
            color: ColorManager.pureBlack,
            size: kIconSizeDefault.sp,
          ),
        ),
      ),
      title: Center(
        child: Text(
          title,
          textAlign: TextAlign.right,
          style: TextStyleManager.bold19(context: context),
        ),
      ),
    );
  }
}
