import 'dart:async';

import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/networking/firebase/firebase_auth_services.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/features/home/presentation/logic/home_cubit/home_cubit.dart';
import 'package:fakahani/features/home/presentation/views/widgets/avatar_image_widget.dart';
import 'package:fakahani/features/home/presentation/views/widgets/general_settings_list_view.dart';
import 'package:fakahani/features/home/presentation/views/widgets/preferences_settings_widgets.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProfileViewBody extends StatelessWidget {
  const ProfileViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child:
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AvatarImageWidget(),
                  Text(
                    context.localization.general,
                    style: TextStyleManager.semiBold13(context: context),
                  ).onlyPadding(bottomPadding: kPaddingDefaultVertical.h),
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        const GeneralSettingListView(),
                        SliverToBoxAdapter(
                          child: Text(
                            context.localization.help,
                            style: TextStyleManager.semiBold13(
                              context: context,
                            ),
                          ).vPadding(kPaddingDefaultVertical.h),
                        ),
                        SliverToBoxAdapter(
                          child: GestureDetector(
                            onTap: () {
                              context.pushNamed(Routes.aboutUsView);
                            },
                            child: Card(
                              margin: EdgeInsets.only(
                                bottom: kPaddingDefaultVertical.h,
                              ),
                              color: ColorManager.lighterBackground,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  kBorderRadiusDefault,
                                ),
                              ),
                              child: ListTile(
                                leading: SvgPicture.asset(
                                  Assets.images.infoCircle,
                                ),
                                title: Text(
                                  context.localization.about_us,
                                  style: TextStyleManager.semiBold13(
                                    context: context,
                                  ),
                                ),
                                trailing: const Icon(Icons.arrow_forward_ios),
                              ),
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: DeleteAccountTile(
                            onDeleteAccount: () async {
                              final homeCubit = context.read<HomeCubit>();
                              final deleted = await homeCubit.deleteAccount();
                              if (!context.mounted) return deleted;
                              if (deleted) {
                                unawaited(
                                  context.pushNamedAndRemoveUntil(
                                    Routes.loginView,
                                    predicate: (route) => false,
                                  ),
                                );
                              } else {
                                context.showSnackBar(
                                  context.localization.delete_account_failed,
                                );
                              }
                              return deleted;
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ).allPadding(
                vPadding: kPaddingDefaultVertical.h,
                hPadding: kPaddingDefaultHorizontal.w,
              ),
        ),
        GestureDetector(
          onTap: () {
            context.read<HomeCubit>().logout();
            context.pushReplacementNamed(Routes.loginView);
          },
          child: Card(
            margin: EdgeInsets.zero,
            elevation: 2,
            color: ColorManager.lighterGreen,
            shape: const RoundedRectangleBorder(),
            child: ListTile(
              title: Center(
                child: Text(
                  context.localization.logout,
                  style: TextStyleManager.semiBold13(context: context),
                ),
              ),
              trailing: SvgPicture.asset(
                Assets.images.logout,
              ).onlyPadding(leftPadding: kSpacingDefault.w),
            ),
          ).onlyPadding(bottomPadding: kPaddingDefaultVertical.h),
        ),
      ],
    );
  }
}
