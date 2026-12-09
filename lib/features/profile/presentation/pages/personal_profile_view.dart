import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:fakahani/core/widgets/custom_secondary_app_bar.dart';
import 'package:fakahani/features/auth/domain/entities/user_entity.dart';
import 'package:fakahani/features/profile/presentation/logic/profile_cubit.dart';
import 'package:fakahani/features/profile/presentation/logic/profile_state.dart';
import 'package:fakahani/features/profile/presentation/pages/widgets/personal_profile_view_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';

class PersonalProfileView extends StatelessWidget {
  const PersonalProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    return Scaffold(
      appBar: customSecondaryAppBar(
        context,
        title: localization.personal_account,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          child: BlocConsumer<ProfileCubit, ProfileState>(
            listener: (context, state) {
              if (state is ProfileError) {
                final offline = looksLikeOfflineError(state.message);
                context.showSnackBar(
                  offline
                      ? localization.network_request_failed_message
                      : state.message,
                );
              }
            },
            builder: (context, state) {
              final UserEntity? user = switch (state) {
                ProfileLoaded(:final user) => user,
                ProfileUpdated(:final user) => user,
                _ => null,
              };
              if (user != null) {
                return PersonalProfileViewBody(
                  key: ValueKey(user.uId),
                  user: user,
                );
              }
              if (state is ProfileError) {
                final offline = looksLikeOfflineError(state.message);
                return offline
                    ? AppStateView.offline(
                        title: localization.something_went_wrong,
                        message:
                            localization.network_request_failed_message,
                      )
                    : AppStateView.error(
                        title: localization.something_went_wrong,
                        message: localization.general_error,
                      );
              }
              return const _ProfileSkeleton();
            },
          ),
        ),
      ),
    );
  }
}

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Shimmer.fromColors(
      baseColor: colors.shimmerBase,
      highlightColor: colors.shimmerHighlight,
      child: ListView(
        children: [
          Center(
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: colors.shimmerBase,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Gaps.h24,
          for (var i = 0; i < 4; i++) ...[
            Container(
              height: 56,
              decoration: BoxDecoration(
                color: colors.shimmerBase,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
            ),
            Gaps.h12,
          ],
        ],
      ),
    );
  }
}
