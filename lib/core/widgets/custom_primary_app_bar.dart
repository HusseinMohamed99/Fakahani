import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_notifications_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomPrimaryAppBar extends StatelessWidget {
  const CustomPrimaryAppBar({super.key});
  final bool isLeading = true;
  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      trailing: const CustomNotificationsWidgets(),
      leading: isLeading
          ? GestureDetector(
              onTap: () {
                context.pop();
              },
              child: Icon(
                Icons.arrow_back_ios_new,
                color: ColorManager.pureBlack,
                size: kIconSizeDefault.sp,
              ),
            )
          : null,
      title: Center(
        child: Text(
          context.localization.best_selling,
          textAlign: TextAlign.right,
          style: TextStyleManager.bold19(context: context),
        ),
      ),
    );
  }
}
