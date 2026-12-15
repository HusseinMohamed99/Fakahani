import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/features/admin/presentation/logic/admin_cubit.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_form_widgets.dart';
import 'package:fakahani/features/subscription/presentation/admin_subscription_discount_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Settings hub (Stage 5): one place linking every admin
/// control — banners, zones, coupons, baskets, subscription
/// discount, gift-wrapping fee (in Zones), and the in-app
/// minimum order editor. Tab jumps go through [onOpenTab].
class AdminSettingsHubTab extends StatefulWidget {
  const AdminSettingsHubTab({
    super.key,
    required this.state,
    required this.onOpenTab,
  });

  final AdminState state;

  /// Tab indexes in AdminView order.
  final ValueChanged<int> onOpenTab;

  @override
  State<AdminSettingsHubTab> createState() => _AdminSettingsHubTabState();
}

class _AdminSettingsHubTabState extends State<AdminSettingsHubTab> {
  late final TextEditingController _minOrderController;

  @override
  void initState() {
    super.initState();
    _minOrderController = TextEditingController(
      text: adminNumText(widget.state.minOrderEgp),
    );
  }

  @override
  void didUpdateWidget(AdminSettingsHubTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.minOrderEgp != widget.state.minOrderEgp) {
      _minOrderController.text = adminNumText(widget.state.minOrderEgp);
    }
  }

  @override
  void dispose() {
    _minOrderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final state = widget.state;
    // AdminView tab order: dashboard, products, orders,
    // inventory, customers, reviews, coupons, baskets,
    // banners, zones, settings.
    final links = <(FakahaniIconKind, String, String, int)>[
      (
        FakahaniIconKind.categories,
        isArabic ? 'بانرات العروض' : 'Promo banners',
        isArabic
            ? '${state.banners.length} بانر'
            : '${state.banners.length} banners',
        8,
      ),
      (
        FakahaniIconKind.location,
        isArabic ? 'مناطق ورسوم التوصيل' : 'Delivery zones & fees',
        isArabic
            ? '${state.zones.length} منطقة · تغليف الهدايا '
                  '${adminNumText(state.giftWrappingFee)} جنيه'
            : '${state.zones.length} zones · gift wrap '
                  '${adminNumText(state.giftWrappingFee)} EGP',
        9,
      ),
      (
        FakahaniIconKind.coupon,
        isArabic ? 'الكوبونات' : 'Coupons',
        isArabic
            ? '${state.coupons.length} كوبون'
            : '${state.coupons.length} coupons',
        6,
      ),
      (
        FakahaniIconKind.cart,
        isArabic ? 'سلال الأسبوع' : 'Weekly baskets',
        isArabic
            ? '${state.baskets.length} سلة'
            : '${state.baskets.length} baskets',
        7,
      ),
      (
        FakahaniIconKind.orders,
        isArabic ? 'الطلبات والمندوبين' : 'Orders & couriers',
        isArabic
            ? '${state.orders.length} طلب'
            : '${state.orders.length} orders',
        2,
      ),
    ];
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          isArabic ? 'إعدادات المتجر' : 'Store settings',
          style: context.textStyles.titleLarge,
        ),
        Gaps.h4,
        Text(
          isArabic
              ? 'الدفع عند الاستلام فقط · توصيل ٦٠ جنيه ومجاني من ١٥٠٠ من غير '
                    'كوبون'
              : 'Cash on delivery only · 60 EGP delivery, free from 1500 '
                    'without a coupon',
          style: context.textStyles.bodyMedium.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        Gaps.h16,
        for (final (icon, title, subtitle, tab) in links)
          Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: ListTile(
              leading: FakahaniIcon(icon, size: 30),
              title: Text(title),
              subtitle: Text(subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => widget.onOpenTab(tab),
            ),
          ),
        const AdminSubscriptionDiscountTile(),
        Gaps.h16,
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const FakahaniIcon(FakahaniIconKind.cart, size: 30),
                    Gaps.w12,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic
                                ? 'الحد الأدنى للطلب (جنيه)'
                                : 'Minimum order (EGP)',
                            style: context.textStyles.labelLarge,
                          ),
                          Text(
                            isArabic
                                ? 'صفر يعني مفيش حد أدنى. لو حددت قيمة في '
                                      'إعدادات التحكم عن بُعد '
                                      'هتكون هي اللي شغالة'
                                : 'Zero means no minimum. A Remote Config '
                                      'value, when set, takes precedence',
                            style: context.textStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Gaps.h12,
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _minOrderController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          suffixText: isArabic ? 'جنيه' : 'EGP',
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    Gaps.w12,
                    FilledButton(
                      onPressed: state.busy
                          ? null
                          : () {
                              final value = parseAdminDouble(
                                _minOrderController.text,
                              );
                              if (value == null || value < 0) return;
                              context.read<AdminCubit>().saveMinOrderEgp(value);
                            },
                      child: Text(isArabic ? 'حفظ' : 'Save'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
