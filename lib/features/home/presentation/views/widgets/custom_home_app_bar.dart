import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_avatar.dart';
import 'package:fakahani/core/widgets/custom_notifications_widgets.dart';
import 'package:flutter/material.dart';

/// Home greeting bar in the identity tokens: avatar in a
/// magenta-tinted circle, greeting + user name, and the
/// existing notifications entry.
class CustomHomeAppBar extends StatelessWidget {
  const CustomHomeAppBar({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final user = getUser();
    return Row(
      children: [
        GestureDetector(
          onTap: onTap,
          child: AppAvatar(name: user.name, imageUrl: user.image, size: 52),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.localization.good_morning,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.bodyMedium.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                user.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.titleMedium,
              ),
            ],
          ),
        ),
        const CustomNotificationsWidgets(),
      ],
    );
  }
}
