import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:fakahani/core/widgets/app_section_header.dart';
import 'package:fakahani/core/widgets/app_text_field.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/features/auth/domain/entities/user_entity.dart';
import 'package:fakahani/features/profile/presentation/logic/profile_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Edit profile basics: name is saved to the existing user
/// document; email/photo are read-only (no Auth-email change or
/// photo-upload backend), and password change uses the existing
/// Firebase Auth call. There is no phone field in the backend.
class PersonalProfileViewBody extends StatefulWidget {
  const PersonalProfileViewBody({super.key, required this.user});

  final UserEntity user;

  @override
  State<PersonalProfileViewBody> createState() =>
      _PersonalProfileViewBodyState();
}

class _PersonalProfileViewBodyState extends State<PersonalProfileViewBody> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController =
      TextEditingController(text: widget.user.name);
  late final _emailController =
      TextEditingController(text: widget.user.email);
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final localization = context.localization;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final newPassword = _newPasswordController.text.trim();
    if (newPassword.isNotEmpty &&
        newPassword != _confirmPasswordController.text.trim()) {
      context.showSnackBar(localization.password_does_not_match);
      return;
    }
    setState(() => _saving = true);
    final cubit = context.read<ProfileCubit>();
    widget.user.name = _nameController.text.trim();
    final saved = await cubit.updateProfile(widget.user);
    var passwordChanged = true;
    if (saved && newPassword.isNotEmpty) {
      passwordChanged = await cubit.changePassword(newPassword);
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved && passwordChanged) {
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      context.showSnackBar(localization.profile_updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    return Form(
      key: _formKey,
      child: ListView(
        children: [
          Center(
            child: ClipOval(
              child: CustomCachedNetworkImageWidget(
                imageURL: widget.user.image,
                width: 96,
                height: 96,
              ),
            ),
          ),
          Gaps.h24,
          Container(
            key: const ValueKey('loyalty-balance-card'),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.stars_outlined,
                      color: colors.primary,
                    ),
                    Gaps.w8,
                    Expanded(
                      child: Text(
                        localization.loyalty_points,
                        style: context.textStyles.titleMedium,
                      ),
                    ),
                    Text(
                      '${widget.user.loyaltyPoints} '
                      '${localization.points_unit}',
                      style: context.textStyles.titleMedium.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Gaps.h8,
                Text(
                  localization.loyalty_explanation,
                  style: context.textStyles.bodyMedium.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Gaps.h24,
          AppSectionHeader(title: localization.personal_information),
          Gaps.h12,
          AppTextField(
            controller: _nameController,
            labelText: localization.full_name,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
            validator: (value) =>
                (value == null || value.trim().isEmpty)
                    ? localization.required_field
                    : null,
          ),
          Gaps.h12,
          AppTextField(
            controller: _emailController,
            labelText: localization.email,
            keyboardType: TextInputType.emailAddress,
            enabled: false,
          ),
          Gaps.h8,
          Text(
            localization.email_read_only_note,
            style: context.textStyles.bodySmall.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          Gaps.h24,
          AppSectionHeader(title: localization.change_password),
          Gaps.h12,
          AppTextField(
            controller: _newPasswordController,
            labelText: localization.new_password,
            obscureText: true,
            textInputAction: TextInputAction.next,
            validator: (value) {
              final password = value?.trim() ?? '';
              if (password.isNotEmpty && password.length < 6) {
                return localization.password_too_short;
              }
              return null;
            },
          ),
          Gaps.h12,
          AppTextField(
            controller: _confirmPasswordController,
            labelText: localization.confirm_password,
            obscureText: true,
            textInputAction: TextInputAction.done,
          ),
          Gaps.h24,
          AppButton.primary(
            label: localization.save_changes,
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
