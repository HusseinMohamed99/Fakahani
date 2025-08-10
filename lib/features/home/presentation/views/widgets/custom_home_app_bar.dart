import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/custom_notifications_widgets.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';

class CustomHomeAppBar extends StatelessWidget {
  const CustomHomeAppBar({super.key, this.onTap});
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      trailing: const CustomNotificationsWidgets(),
      leading: GestureDetector(
        onTap: onTap,
        child: CircleAvatar(
          radius: 30,
          backgroundColor: ColorManager.primaryGreen,
          child: ClipOval(
            child: CustomCachedNetworkImageWidget(
              imageURL: getUser().image,
              fit: BoxFit.fitHeight,
            ),
          ),
        ),
      ),
      title: Text(
        context.localization.good_morning,
        textAlign: TextAlign.right,
        style: TextStyleManager.regular16(
          context: context,
        ).copyWith(color: ColorManager.mediumGrey),
      ),
      subtitle: Text(
        getUser().name,
        textAlign: TextAlign.right,
        style: TextStyleManager.bold16(
          context: context,
        ).copyWith(color: ColorManager.darkBlack),
      ),
    );
  }
}
