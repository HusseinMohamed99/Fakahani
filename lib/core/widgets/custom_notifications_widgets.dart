import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/features/notifications/presentation/logic/notifications_cubit.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Header bell with a live unread badge. The badge reads the
/// shared [NotificationsCubit]; when DI is not set up (bare
/// widget tests) or nobody is signed in it degrades to the
/// plain bell.
class CustomNotificationsWidgets extends StatelessWidget {
  const CustomNotificationsWidgets({super.key, this.isNotifications = true});

  final bool isNotifications;

  @override
  Widget build(BuildContext context) {
    final bell = GestureDetector(
      onTap: () {
        if (isNotifications) {
          context.pushNamed(Routes.notificationView);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: kPaddingMediumHorizontal,
          vertical: kPaddingMediumVertical,
        ),
        decoration: const ShapeDecoration(
          color: ColorManager.notificationShape,
          shape: OvalBorder(),
        ),
        child: SvgPicture.asset(
          const $AssetsImagesGen().notificationIcon,
          width: kSizeDefaultWidth.w,
          height: kSizeDefaultHeight.h,
        ),
      ),
    );
    if (!isNotifications ||
        !getIt.isRegistered<NotificationsCubit>()) {
      return bell;
    }
    final cubit = getIt<NotificationsCubit>();
    final userId = tryGetUserId();
    if (userId != null) cubit.ensureStarted(userId);
    return BlocProvider<NotificationsCubit>.value(
      value: cubit,
      child: BlocBuilder<NotificationsCubit, NotificationsState>(
        buildWhen: (previous, current) =>
            previous.unreadCount != current.unreadCount,
        builder: (context, state) {
          final unread = state.unreadCount;
          if (unread == 0) return bell;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              bell,
              PositionedDirectional(
                top: -4,
                end: -4,
                child: Container(
                  key: const ValueKey('notifications-unread-badge'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    unread > 99 ? '99+' : '$unread',
                    style: TextStyle(
                      color: context.colors.onPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
