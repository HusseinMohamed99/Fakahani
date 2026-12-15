import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/features/admin/presentation/logic/admin_cubit.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_form_widgets.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_slot.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_zone.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Admin delivery zones (Stage 4) in the Firestore
/// `delivery_zones` collection: list, add, edit, delete and
/// toggle active, plus the store gift-wrapping fee
/// (`settings/store.giftWrappingFee`, 0 = free wrapping).
/// Checkout offers only active zones; with no zone chosen the
/// standard delivery rule applies unchanged.
class AdminZonesTab extends StatelessWidget {
  const AdminZonesTab({
    super.key,
    required this.zones,
    required this.giftWrappingFee,
  });

  final List<DeliveryZone> zones;
  final double giftWrappingFee;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final localization = context.localization;
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            children: <Widget>[
              if (zones.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    isArabic
                        ? 'لا توجد مناطق توصيل بعد. من غير مناطق، '
                              'التوصيل بالقاعدة العادية: ٦٠ جنيه ومجاني من '
                              '١٥٠٠ من غير كوبون.'
                        : 'No delivery zones yet. Without zones, '
                              'delivery uses the standard rule: 60 EGP, '
                              'free from 1500 without a coupon.',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                for (final zone in zones)
                  ListTile(
                    leading: FakahaniIcon(
                      FakahaniIconKind.delivery,
                      color: context.colors.primary,
                      accentColor: context.colors.accent,
                    ),
                    title: Text(zone.nameFor(isArabic: isArabic)),
                    subtitle: Text(() {
                      final freeText = zone.freeThreshold > 0
                          ? ' • ${isArabic ? 'مجاني من' : 'free from'} '
                                '${adminNumText(zone.freeThreshold)} '
                                '${localization.egp}'
                          : '';
                      final slotsText = zone.slots.isNotEmpty
                          ? ' • ${zone.slots.join(', ')}'
                          : '';
                      final activeText = zone.isActive
                          ? ''
                          : ' • ${isArabic ? 'موقوفة' : 'Inactive'}';
                      return '${adminNumText(zone.fee)} ${localization.egp}'
                          '$freeText$slotsText$activeText';
                    }()),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Switch(
                          key: ValueKey('zone-active-${zone.id}'),
                          value: zone.isActive,
                          onChanged: (value) => context
                              .read<AdminCubit>()
                              .saveZone(zone.copyWith(isActive: value)),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (action) =>
                              _onAction(context, zone, action),
                          itemBuilder: (context) => <PopupMenuEntry<String>>[
                            PopupMenuItem<String>(
                              value: 'edit',
                              child: Text(localization.edit),
                            ),
                            PopupMenuItem<String>(
                              value: 'delete',
                              child: Text(localization.delete),
                            ),
                          ],
                        ),
                      ],
                    ),
                    onTap: () => _edit(context, zone),
                  ),
              const Divider(height: AppSpacing.lg),
              _GiftWrappingFeeCard(fee: giftWrappingFee),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            key: const ValueKey('admin-add-zone'),
            onPressed: () => _edit(context, null),
            icon: const Icon(Icons.add),
            label: Text(isArabic ? 'إضافة منطقة توصيل' : 'Add delivery zone'),
          ),
        ),
      ],
    );
  }

  Future<void> _onAction(
    BuildContext context,
    DeliveryZone zone,
    String action,
  ) async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    switch (action) {
      case 'edit':
        await _edit(context, zone);
      case 'delete':
        final confirmed = await showAdminConfirm(
          context,
          title: context.localization.delete,
          message:
              '${zone.nameFor(isArabic: isArabic)}\n'
              '${context.localization.admin_delete_confirm}',
        );
        if (confirmed && context.mounted) {
          await context.read<AdminCubit>().deleteZone(zone.id);
        }
    }
  }

  Future<void> _edit(BuildContext context, DeliveryZone? existing) async {
    final saved = await showDialog<DeliveryZone>(
      context: context,
      builder: (_) => _ZoneFormDialog(existing: existing),
    );
    if (saved == null || !context.mounted) return;
    await context.read<AdminCubit>().saveZone(saved);
  }
}

/// Gift-wrapping fee editor. 0 honestly means free wrapping;
/// checkout shows the fee before the customer confirms.
class _GiftWrappingFeeCard extends StatefulWidget {
  const _GiftWrappingFeeCard({required this.fee});

  final double fee;

  @override
  State<_GiftWrappingFeeCard> createState() => _GiftWrappingFeeCardState();
}

class _GiftWrappingFeeCardState extends State<_GiftWrappingFeeCard> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: adminNumText(widget.fee));
  }

  @override
  void didUpdateWidget(_GiftWrappingFeeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fee != widget.fee) {
      _controller.text = adminNumText(widget.fee);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save(bool isArabic) async {
    final fee = parseAdminDouble(_controller.text);
    if (fee == null || fee < 0) {
      setState(
        () => _error = isArabic
            ? 'اكتب رسوم تغليف صحيحة، وصفر يعني التغليف مجاني'
            : 'Enter a valid wrapping fee; 0 means free wrapping',
      );
      return;
    }
    setState(() => _error = null);
    await context.read<AdminCubit>().saveGiftWrappingFee(fee);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final localization = context.localization;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.card_giftcard_outlined, color: context.colors.primary),
              Gaps.w8,
              Expanded(
                child: Text(
                  isArabic ? 'رسوم تغليف الهدايا' : 'Gift wrapping fee',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          Gaps.h4,
          Text(
            isArabic
                ? 'بتتضاف على الطلب لما العميل يفعّل وضع الهدية والتغليف. صفر '
                      'يعني التغليف مجاني.'
                : 'Added when the customer turns on gift mode with '
                      'wrapping. 0 means wrapping is free.',
          ),
          Gaps.h12,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: adminField(
                  _controller,
                  '${isArabic ? 'الرسوم' : 'Fee'} (${localization.egp})',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              Gaps.w12,
              FilledButton(
                key: const ValueKey('admin-save-gift-fee'),
                onPressed: () => _save(isArabic),
                child: Text(localization.save_changes),
              ),
            ],
          ),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    );
  }
}

class _ZoneFormDialog extends StatefulWidget {
  const _ZoneFormDialog({required this.existing});

  final DeliveryZone? existing;

  @override
  State<_ZoneFormDialog> createState() => _ZoneFormDialogState();
}

class _ZoneFormDialogState extends State<_ZoneFormDialog> {
  late final TextEditingController _id;
  late final TextEditingController _nameAr;
  late final TextEditingController _nameEn;
  late final TextEditingController _fee;
  late final TextEditingController _freeThreshold;
  late final TextEditingController _slots;
  late final TextEditingController _sortOrder;
  bool _active = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final z = widget.existing;
    _id = TextEditingController(text: z?.id ?? '');
    _nameAr = TextEditingController(text: z?.nameAr ?? '');
    _nameEn = TextEditingController(text: z?.nameEn ?? '');
    _fee = TextEditingController(text: adminNumText(z?.fee));
    _freeThreshold = TextEditingController(
      text: adminNumText(z?.freeThreshold ?? 0),
    );
    _slots = TextEditingController(text: z?.slots.join(', ') ?? '');
    _sortOrder = TextEditingController(text: '${z?.sortOrder ?? 0}');
    _active = z?.isActive ?? true;
  }

  @override
  void dispose() {
    for (final controller in <TextEditingController>[
      _id,
      _nameAr,
      _nameEn,
      _fee,
      _freeThreshold,
      _slots,
      _sortOrder,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit(bool isArabic) {
    String fail(String ar, String en) => isArabic ? ar : en;
    final nameAr = _nameAr.text.trim();
    final nameEn = _nameEn.text.trim();
    if (nameAr.isEmpty && nameEn.isEmpty) {
      setState(
        () => _error = fail(
          'اكتب اسم المنطقة بالعربي أو الإنجليزية على الأقل',
          'Enter a zone name in Arabic or English',
        ),
      );
      return;
    }
    final fee = parseAdminDouble(_fee.text);
    final freeThreshold = _freeThreshold.text.trim().isEmpty
        ? 0.0
        : parseAdminDouble(_freeThreshold.text);
    if (fee == null || fee < 0 || freeThreshold == null || freeThreshold < 0) {
      setState(
        () => _error = fail(
          'رسوم التوصيل وحد التوصيل المجاني لازم يكونوا أرقام مش سالبة',
          'Delivery fee and free threshold must be non-negative numbers',
        ),
      );
      return;
    }
    final slots = _slots.text
        .split(RegExp(r'[,\n]'))
        .map((slot) => slot.trim())
        .where((slot) => slot.isNotEmpty)
        .toList();
    final validSlotIds = DeliverySlots.all.map((slot) => slot.id).toSet();
    final invalid = slots.where((slot) => !validSlotIds.contains(slot));
    if (invalid.isNotEmpty) {
      setState(
        () => _error = fail(
          'مواعيد غير صحيحة: ${invalid.join(', ')}. '
              'مثال: today_9_12, tomorrow_15_18',
          'Unknown slots: ${invalid.join(', ')}. '
              'Example: today_9_12, tomorrow_15_18',
        ),
      );
      return;
    }
    final rawId = _id.text.trim();
    final id = rawId.isNotEmpty
        ? rawId.replaceAll(RegExp(r'\s+'), '-')
        : 'zone-${DateTime.now().millisecondsSinceEpoch}';
    Navigator.of(context).pop(
      DeliveryZone(
        id: id,
        nameAr: nameAr,
        nameEn: nameEn,
        fee: fee,
        freeThreshold: freeThreshold,
        slots: slots,
        isActive: _active,
        sortOrder: parseAdminInt(_sortOrder.text) ?? 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    const number = TextInputType.numberWithOptions(decimal: true);
    return AlertDialog(
      title: Text(
        widget.existing == null
            ? (isArabic ? 'إضافة منطقة توصيل' : 'Add delivery zone')
            : (isArabic ? 'تعديل منطقة التوصيل' : 'Edit delivery zone'),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              adminField(_nameAr, localization.admin_name_ar),
              adminField(_nameEn, localization.admin_name_en),
              adminField(
                _fee,
                isArabic ? 'رسوم التوصيل (جنيه)' : 'Delivery fee (EGP)',
                keyboardType: number,
              ),
              adminField(
                _freeThreshold,
                isArabic
                    ? 'توصيل مجاني من (جنيه، صفر = لا يوجد)'
                    : 'Free delivery from (EGP, 0 = never)',
                keyboardType: number,
              ),
              adminField(
                _slots,
                isArabic
                    ? 'مواعيد المنطقة (اختياري): today_9_12, tomorrow_15_18'
                    : 'Zone slots (optional): today_9_12, tomorrow_15_18',
                maxLines: 2,
              ),
              adminField(
                _sortOrder,
                isArabic ? 'ترتيب الظهور' : 'Sort order',
                keyboardType: TextInputType.number,
              ),
              adminField(
                _id,
                isArabic ? 'معرّف المنطقة (اختياري)' : 'Zone id (optional)',
                enabled: widget.existing == null,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(isArabic ? 'المنطقة مفعّلة' : 'Zone active'),
                value: _active,
                onChanged: (value) => setState(() => _active = value),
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
          onPressed: () => _submit(isArabic),
          child: Text(localization.save_changes),
        ),
      ],
    );
  }
}
