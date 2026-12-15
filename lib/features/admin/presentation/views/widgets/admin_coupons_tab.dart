import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/features/admin/domain/admin_validation.dart';
import 'package:fakahani/features/admin/presentation/logic/admin_cubit.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_form_widgets.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Admin coupons in the Firestore `coupons` collection,
/// matching the PR2 Coupon model checkout already reads.
class AdminCouponsTab extends StatelessWidget {
  const AdminCouponsTab({super.key, required this.coupons});

  final List<Coupon> coupons;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    return Column(
      children: <Widget>[
        Expanded(
          child: coupons.isEmpty
              ? Center(child: Text(localization.admin_empty_coupons))
              : ListView.builder(
                  itemCount: coupons.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Coupon coupon = coupons[index];
                    final String discount = coupon.percentOff != null
                        ? '${adminNumText(coupon.percentOff)}%'
                        : '${adminNumText(coupon.fixedOff)} '
                              '${localization.egp}';
                    return ListTile(
                      leading: Icon(
                        Icons.local_offer,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(coupon.code),
                      subtitle: Text(() {
                        final inactive = coupon.active
                            ? ''
                            : ' • ${localization.coupon_inactive}';
                        final exp = coupon.expiresAt;
                        final expText = exp != null
                            ? ' • ${exp.toIso8601String().split('T').first}'
                            : '';
                        return '$discount • ${localization.admin_min_subtotal}'
                            ': ${adminNumText(coupon.minSubtotal)}'
                            '$inactive$expText';
                      }()),
                      trailing: PopupMenuButton<String>(
                        onSelected: (String action) =>
                            _onAction(context, coupon, action),
                        itemBuilder: (BuildContext context) =>
                            <PopupMenuEntry<String>>[
                              PopupMenuItem<String>(
                                value: 'edit',
                                child: Text(localization.edit),
                              ),
                              if (coupon.active)
                                PopupMenuItem<String>(
                                  value: 'deactivate',
                                  child: Text(localization.admin_deactivate),
                                ),
                              PopupMenuItem<String>(
                                value: 'delete',
                                child: Text(localization.delete),
                              ),
                            ],
                      ),
                      onTap: () => _edit(context, coupon),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: () => _edit(context, null),
            icon: const Icon(Icons.add),
            label: Text(localization.admin_add_coupon),
          ),
        ),
      ],
    );
  }

  Future<void> _onAction(
    BuildContext context,
    Coupon coupon,
    String action,
  ) async {
    final AdminCubit cubit = context.read<AdminCubit>();
    switch (action) {
      case 'edit':
        await _edit(context, coupon);
      case 'deactivate':
        await cubit.saveCoupon(
          Coupon(
            code: coupon.code,
            percentOff: coupon.percentOff,
            fixedOff: coupon.fixedOff,
            minSubtotal: coupon.minSubtotal,
            maxDiscount: coupon.maxDiscount,
            expiresAt: coupon.expiresAt,
            active: false,
          ),
        );
      case 'delete':
        final bool confirmed = await showAdminConfirm(
          context,
          title: context.localization.delete,
          message:
              '${coupon.code}\n${context.localization.admin_delete_confirm}',
        );
        if (confirmed) await cubit.deleteCoupon(coupon.code);
    }
  }

  Future<void> _edit(BuildContext context, Coupon? existing) async {
    final Coupon? saved = await showDialog<Coupon>(
      context: context,
      builder: (_) => _CouponFormDialog(existing: existing),
    );
    if (saved == null || !context.mounted) return;
    await context.read<AdminCubit>().saveCoupon(saved);
  }
}

class _CouponFormDialog extends StatefulWidget {
  const _CouponFormDialog({required this.existing});

  final Coupon? existing;

  @override
  State<_CouponFormDialog> createState() => _CouponFormDialogState();
}

class _CouponFormDialogState extends State<_CouponFormDialog> {
  late final TextEditingController _code;
  late final TextEditingController _percent;
  late final TextEditingController _fixed;
  late final TextEditingController _min;
  late final TextEditingController _cap;
  late final TextEditingController _expires;
  bool _active = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final Coupon? c = widget.existing;
    _code = TextEditingController(text: c?.code ?? '');
    _percent = TextEditingController(text: adminNumText(c?.percentOff));
    _fixed = TextEditingController(text: adminNumText(c?.fixedOff));
    _min = TextEditingController(text: adminNumText(c?.minSubtotal ?? 0));
    _cap = TextEditingController(text: adminNumText(c?.maxDiscount));
    _expires = TextEditingController(
      text: c?.expiresAt?.toIso8601String().split('T').first ?? '',
    );
    _active = c?.active ?? true;
  }

  @override
  void dispose() {
    for (final TextEditingController controller in <TextEditingController>[
      _code,
      _percent,
      _fixed,
      _min,
      _cap,
      _expires,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final CouponFormInput input = CouponFormInput(
      code: _code.text,
      percentOff: _percent.text.trim().isEmpty
          ? null
          : parseAdminDouble(_percent.text),
      fixedOff: _fixed.text.trim().isEmpty
          ? null
          : parseAdminDouble(_fixed.text),
      minSubtotal: parseAdminDouble(_min.text) ?? -1,
      maxDiscount: _cap.text.trim().isEmpty
          ? null
          : parseAdminDouble(_cap.text),
      expiresAtText: _expires.text,
    );
    final List<AdminFormError> errors = validateCouponForm(input);
    if (errors.isNotEmpty) {
      setState(() => _error = adminErrorText(context, errors.first));
      return;
    }
    Navigator.of(context).pop(
      Coupon(
        code: Coupon.normalizeCode(_code.text),
        percentOff: input.percentOff,
        fixedOff: input.fixedOff,
        minSubtotal: input.minSubtotal,
        maxDiscount: input.maxDiscount,
        expiresAt: DateTime.tryParse(_expires.text.trim()),
        active: _active,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    const TextInputType number = TextInputType.numberWithOptions(decimal: true);
    return AlertDialog(
      title: Text(
        widget.existing == null
            ? localization.admin_add_coupon
            : localization.admin_edit_coupon,
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              adminField(
                _code,
                localization.admin_code,
                enabled: widget.existing == null,
              ),
              adminField(
                _percent,
                localization.admin_percent_off,
                keyboardType: number,
              ),
              adminField(
                _fixed,
                localization.admin_fixed_off,
                keyboardType: number,
              ),
              adminField(
                _min,
                localization.admin_min_subtotal,
                keyboardType: number,
              ),
              adminField(
                _cap,
                localization.admin_max_discount,
                keyboardType: number,
              ),
              adminField(_expires, localization.admin_expires_at),
              SwitchListTile(
                title: Text(localization.admin_coupon_active),
                value: _active,
                onChanged: (bool value) => setState(() => _active = value),
              ),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(localization.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(localization.save_changes),
        ),
      ],
    );
  }
}
