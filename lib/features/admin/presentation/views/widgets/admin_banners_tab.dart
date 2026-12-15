import 'package:fakahani/core/entities/promo_banner.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/core/widgets/scrollable_choice_row.dart';
import 'package:fakahani/features/admin/presentation/logic/admin_cubit.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Admin promo banners (Stage 4) in the Firestore `banners`
/// collection: list, add, edit, delete and toggle active.
/// Only active in-window banners reach the home carousel;
/// inactive/expired ones stay visible here so they can be
/// re-activated. Labels follow the Stage 1–3 inline ar/en
/// pattern for new surfaces.
class AdminBannersTab extends StatelessWidget {
  const AdminBannersTab({super.key, required this.banners});

  final List<PromoBanner> banners;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final now = DateTime.now();
    return Column(
      children: <Widget>[
        Expanded(
          child: banners.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      isArabic
                          ? 'لا توجد بانرات بعد. أضف أول بانر وهيظهر في '
                                'الرئيسية.'
                          : 'No banners yet. Add the first one and it '
                                'will show on the home screen.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: banners.length,
                  itemBuilder: (BuildContext context, int index) {
                    final banner = banners[index];
                    final visible = banner.isVisibleAt(now);
                    return ListTile(
                      leading: FakahaniIcon(
                        FakahaniIconKind.coupon,
                        color: context.colors.primary,
                        accentColor: context.colors.accent,
                      ),
                      title: Text(
                        banner.titleFor(isArabic: isArabic).isEmpty
                            ? banner.id
                            : banner.titleFor(isArabic: isArabic),
                      ),
                      subtitle: Text(() {
                        final statusText = visible
                            ? (isArabic ? 'ظاهر الآن' : 'Live now')
                            : banner.isActive
                            ? (isArabic
                                  ? 'خارج فترة العرض'
                                  : 'Outside its window')
                            : (isArabic ? 'موقوف' : 'Inactive');
                        final hasWindow =
                            banner.startAt != null || banner.endAt != null;
                        final windowText = hasWindow
                            ? ' • ${_dateText(banner.startAt)} → '
                                  '${_dateText(banner.endAt)}'
                            : '';
                        return '${_targetLabel(banner, isArabic)} • '
                            '$statusText$windowText';
                      }()),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Switch(
                            key: ValueKey('banner-active-${banner.id}'),
                            value: banner.isActive,
                            onChanged: (value) => context
                                .read<AdminCubit>()
                                .saveBanner(banner.copyWith(isActive: value)),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (action) =>
                                _onAction(context, banner, action),
                            itemBuilder: (context) => <PopupMenuEntry<String>>[
                              PopupMenuItem<String>(
                                value: 'edit',
                                child: Text(context.localization.edit),
                              ),
                              PopupMenuItem<String>(
                                value: 'delete',
                                child: Text(context.localization.delete),
                              ),
                            ],
                          ),
                        ],
                      ),
                      onTap: () => _edit(context, banner),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            key: const ValueKey('admin-add-banner'),
            onPressed: () => _edit(context, null),
            icon: const Icon(Icons.add),
            label: Text(isArabic ? 'إضافة بانر' : 'Add banner'),
          ),
        ),
      ],
    );
  }

  String _dateText(DateTime? date) =>
      date == null ? '…' : date.toIso8601String().split('T').first;

  String _targetLabel(PromoBanner banner, bool isArabic) {
    return switch (banner.targetType) {
      BannerTargetType.category =>
        '${isArabic ? 'قسم' : 'Category'}: ${banner.targetId}',
      BannerTargetType.product =>
        '${isArabic ? 'منتج' : 'Product'}: ${banner.targetId}',
      BannerTargetType.deals => isArabic ? 'عروض اليوم' : "Today's deals",
    };
  }

  Future<void> _onAction(
    BuildContext context,
    PromoBanner banner,
    String action,
  ) async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    switch (action) {
      case 'edit':
        await _edit(context, banner);
      case 'delete':
        final confirmed = await showAdminConfirm(
          context,
          title: context.localization.delete,
          message:
              '${banner.titleFor(isArabic: isArabic)}\n'
              '${context.localization.admin_delete_confirm}',
        );
        if (confirmed && context.mounted) {
          await context.read<AdminCubit>().deleteBanner(banner.id);
        }
    }
  }

  Future<void> _edit(BuildContext context, PromoBanner? existing) async {
    final saved = await showDialog<PromoBanner>(
      context: context,
      builder: (_) => _BannerFormDialog(existing: existing),
    );
    if (saved == null || !context.mounted) return;
    await context.read<AdminCubit>().saveBanner(saved);
  }
}

class _BannerFormDialog extends StatefulWidget {
  const _BannerFormDialog({required this.existing});

  final PromoBanner? existing;

  @override
  State<_BannerFormDialog> createState() => _BannerFormDialogState();
}

class _BannerFormDialogState extends State<_BannerFormDialog> {
  late final TextEditingController _id;
  late final TextEditingController _titleAr;
  late final TextEditingController _titleEn;
  late final TextEditingController _imageUrl;
  late final TextEditingController _targetId;
  late final TextEditingController _sortOrder;
  late final TextEditingController _startAt;
  late final TextEditingController _endAt;
  late BannerTargetType _targetType;
  bool _active = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final b = widget.existing;
    _id = TextEditingController(text: b?.id ?? '');
    _titleAr = TextEditingController(text: b?.titleAr ?? '');
    _titleEn = TextEditingController(text: b?.titleEn ?? '');
    _imageUrl = TextEditingController(text: b?.imageUrl ?? '');
    _targetId = TextEditingController(text: b?.targetId ?? '');
    _sortOrder = TextEditingController(text: '${b?.sortOrder ?? 0}');
    _startAt = TextEditingController(
      text: b?.startAt?.toIso8601String().split('T').first ?? '',
    );
    _endAt = TextEditingController(
      text: b?.endAt?.toIso8601String().split('T').first ?? '',
    );
    _targetType = b?.targetType ?? BannerTargetType.deals;
    _active = b?.isActive ?? true;
  }

  @override
  void dispose() {
    for (final controller in <TextEditingController>[
      _id,
      _titleAr,
      _titleEn,
      _imageUrl,
      _targetId,
      _sortOrder,
      _startAt,
      _endAt,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit(bool isArabic) {
    String fail(String ar, String en) => isArabic ? ar : en;
    final titleAr = _titleAr.text.trim();
    final titleEn = _titleEn.text.trim();
    if (titleAr.isEmpty && titleEn.isEmpty) {
      setState(
        () => _error = fail(
          'اكتب عنوان البانر بالعربي أو الإنجليزية على الأقل',
          'Enter a banner title in Arabic or English',
        ),
      );
      return;
    }
    final imageUrl = _imageUrl.text.trim();
    if (imageUrl.isNotEmpty &&
        !imageUrl.startsWith('http://') &&
        !imageUrl.startsWith('https://')) {
      setState(
        () => _error = fail(
          'رابط الصورة لازم يبدأ بـ http:// أو https://',
          'Image URL must start with http:// or https://',
        ),
      );
      return;
    }
    final targetId = _targetId.text.trim();
    if (_targetType != BannerTargetType.deals && targetId.isEmpty) {
      setState(
        () => _error = fail(
          'اكتب معرّف القسم أو كود المنتج اللي البانر هيفتحه',
          'Enter the category id or product code this banner opens',
        ),
      );
      return;
    }
    DateTime? parseDate(String text, {bool endOfDay = false}) {
      final trimmed = text.trim();
      if (trimmed.isEmpty) return null;
      final parsed = DateTime.tryParse(trimmed);
      if (parsed == null) return null;
      return endOfDay && trimmed.length == 10
          ? DateTime(parsed.year, parsed.month, parsed.day, 23, 59, 59)
          : parsed;
    }

    final startText = _startAt.text.trim();
    final endText = _endAt.text.trim();
    final startAt = parseDate(startText);
    final endAt = parseDate(endText, endOfDay: true);
    if ((startText.isNotEmpty && startAt == null) ||
        (endText.isNotEmpty && endAt == null) ||
        (startAt != null && endAt != null && endAt.isBefore(startAt))) {
      setState(
        () => _error = fail(
          'راجع تواريخ العرض بصيغة 2026-12-31، والنهاية بعد البداية',
          'Check the display dates (2026-12-31); end must be after start',
        ),
      );
      return;
    }
    final rawId = _id.text.trim();
    final id = rawId.isNotEmpty
        ? rawId.replaceAll(RegExp(r'\s+'), '-')
        : 'banner-${DateTime.now().millisecondsSinceEpoch}';
    Navigator.of(context).pop(
      PromoBanner(
        id: id,
        titleAr: titleAr,
        titleEn: titleEn,
        imageUrl: imageUrl,
        targetType: _targetType,
        targetId: _targetType == BannerTargetType.deals ? '' : targetId,
        isActive: _active,
        sortOrder: parseAdminInt(_sortOrder.text) ?? 0,
        startAt: startAt,
        endAt: endAt,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return AlertDialog(
      title: Text(
        widget.existing == null
            ? (isArabic ? 'إضافة بانر' : 'Add banner')
            : (isArabic ? 'تعديل البانر' : 'Edit banner'),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              adminField(
                _titleAr,
                isArabic ? 'العنوان بالعربي' : 'Title (Arabic)',
              ),
              adminField(
                _titleEn,
                isArabic ? 'العنوان بالإنجليزية' : 'Title (English)',
              ),
              adminField(_imageUrl, localization.admin_image_url),
              Text(
                isArabic ? 'البانر يفتح' : 'Banner opens',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              ScrollableChoiceRow(
                spacing: 8,
                children: <Widget>[
                  for (final type in BannerTargetType.values)
                    ChoiceChip(
                      key: ValueKey('banner-target-${type.name}'),
                      label: Text(switch (type) {
                        BannerTargetType.category =>
                          isArabic ? 'قسم' : 'Category',
                        BannerTargetType.product =>
                          isArabic ? 'منتج' : 'Product',
                        BannerTargetType.deals =>
                          isArabic ? 'عروض اليوم' : "Today's deals",
                      }),
                      selected: _targetType == type,
                      onSelected: (_) => setState(() => _targetType = type),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (_targetType != BannerTargetType.deals)
                adminField(
                  _targetId,
                  _targetType == BannerTargetType.category
                      ? (isArabic
                            ? 'معرّف القسم (مثال: fruits)'
                            : 'Category id (e.g. fruits)')
                      : (isArabic ? 'كود المنتج' : 'Product code'),
                ),
              adminField(
                _sortOrder,
                isArabic ? 'ترتيب الظهور' : 'Sort order',
                keyboardType: TextInputType.number,
              ),
              adminField(
                _startAt,
                isArabic
                    ? 'بداية العرض (2026-12-31، اختياري)'
                    : 'Starts (2026-12-31, optional)',
              ),
              adminField(
                _endAt,
                isArabic
                    ? 'نهاية العرض (2026-12-31، اختياري)'
                    : 'Ends (2026-12-31, optional)',
              ),
              adminField(
                _id,
                isArabic ? 'معرّف البانر (اختياري)' : 'Banner id (optional)',
                enabled: widget.existing == null,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(isArabic ? 'البانر مفعّل' : 'Banner active'),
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
