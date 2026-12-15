import 'dart:math' as math;

import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/features/admin/domain/dashboard_stats.dart';
import 'package:fakahani/features/admin/presentation/logic/admin_cubit.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_form_widgets.dart';
import 'package:flutter/material.dart';

/// Strong admin dashboard overview (Stage 5): real KPIs
/// (today / 7 days / 30 days / all time), a CustomPainter
/// 7-day sales chart (no chart package), top products and
/// low-stock alerts. Honest empty states throughout.
class AdminDashboardTab extends StatelessWidget {
  const AdminDashboardTab({super.key, required this.state});

  final AdminState state;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final stats = DashboardStats.compute(
      orders: state.orders,
      products: state.products,
      now: DateTime.now(),
    );
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        _HeroCard(stats: stats, isArabic: isArabic),
        Gaps.h16,
        _KpiRow(stats: stats, isArabic: isArabic),
        Gaps.h16,
        _SectionCard(
          title: isArabic ? 'مبيعات آخر ٧ أيام' : 'Last 7 days sales',
          icon: FakahaniIconKind.orders,
          child: stats.hasSales
              ? SalesChart(days: stats.lastSevenDays, isArabic: isArabic)
              : _EmptyNote(
                  text: isArabic
                      ? 'لسه مفيش طلبات — أول طلب هيظهر هنا'
                      : 'No orders yet — the first order will show here',
                ),
        ),
        Gaps.h16,
        _SectionCard(
          title: isArabic ? 'الأكثر مبيعًا' : 'Top products',
          icon: FakahaniIconKind.loyalty,
          child: stats.topProducts.isEmpty
              ? _EmptyNote(
                  text: isArabic
                      ? 'لسه مفيش مبيعات تتحسب'
                      : 'No sales to rank yet',
                )
              : Column(
                  children: [
                    for (var i = 0; i < stats.topProducts.length; i++)
                      ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          backgroundColor: context.colors.primaryContainer,
                          child: Text('${i + 1}'),
                        ),
                        title: Text(
                          stats.topProducts[i].nameFor(isArabic: isArabic),
                        ),
                        subtitle: Text(
                          isArabic
                              ? 'اتباع ${stats.topProducts[i].quantity}'
                              : 'Sold ${stats.topProducts[i].quantity}',
                        ),
                        trailing: Text(
                          '${adminNumText(stats.topProducts[i].revenue)} '
                          '${isArabic ? 'جنيه' : 'EGP'}',
                          style: context.textStyles.labelLarge,
                        ),
                      ),
                  ],
                ),
        ),
        Gaps.h16,
        _SectionCard(
          title: isArabic ? 'تنبيه المخزون' : 'Stock alerts',
          icon: FakahaniIconKind.warning,
          child: stats.lowStock.isEmpty
              ? _EmptyNote(
                  text: isArabic
                      ? 'المخزون تمام، مفيش منتج قرب يخلص'
                      : 'Stock is healthy — nothing running low',
                )
              : Column(
                  children: [
                    for (final product in stats.lowStock)
                      ListTile(
                        dense: true,
                        leading: Icon(
                          product.stock! <= 0
                              ? Icons.remove_shopping_cart_outlined
                              : Icons.inventory_2_outlined,
                          color: product.stock! <= 0
                              ? context.colors.error
                              : context.colors.warning,
                        ),
                        title: Text(product.nameFor(isArabic: isArabic)),
                        trailing: Text(
                          product.stock! <= 0
                              ? (isArabic ? 'خلص' : 'Out of stock')
                              : (isArabic
                                    ? 'باقي ${product.stock}'
                                    : '${product.stock} left'),
                          style: context.textStyles.labelLarge.copyWith(
                            color: product.stock! <= 0
                                ? context.colors.error
                                : context.colors.warning,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.stats, required this.isArabic});

  final DashboardStats stats;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[colors.secondary, colors.primary],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FakahaniIcon(FakahaniIconKind.admin, size: 30),
              Gaps.w12,
              Expanded(
                child: Text(
                  isArabic ? 'لوحة فاكهاني' : 'Fakahani dashboard',
                  style: context.textStyles.titleLarge.copyWith(
                    color: colors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
          Gaps.h16,
          Text(
            isArabic ? 'مبيعات النهاردة' : "Today's sales",
            style: context.textStyles.bodyMedium.copyWith(
              color: colors.onPrimary,
            ),
          ),
          Text(
            '${adminNumText(stats.today.sales)} ${isArabic ? 'جنيه' : 'EGP'}',
            style: context.textStyles.headlineMedium.copyWith(
              color: colors.accent,
              fontWeight: FontWeight.w900,
            ),
          ),
          Gaps.h8,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _HeroChip(
                  label: isArabic
                      ? 'طلبات النهاردة ${stats.today.orders}'
                      : 'Orders today ${stats.today.orders}',
                ),
                Gaps.w8,
                _HeroChip(
                  label: isArabic
                      ? 'مستنية تأكيد ${stats.pendingOrders}'
                      : 'Awaiting action ${stats.pendingOrders}',
                ),
                Gaps.w8,
                _HeroChip(
                  label: isArabic
                      ? 'طلبات شغالة ${stats.activeOrders}'
                      : 'Active orders ${stats.activeOrders}',
                ),
                Gaps.w8,
                _HeroChip(
                  label: isArabic
                      ? 'خلص من المخزون ${stats.outOfStockCount}'
                      : 'Out of stock ${stats.outOfStockCount}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: colors.accent),
      ),
      child: Text(
        label,
        style: context.textStyles.bodySmall.copyWith(
          color: colors.onPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _KpiRow extends StatelessWidget {
  const _KpiRow({required this.stats, required this.isArabic});

  final DashboardStats stats;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final cards = <(String, SalesWindow)>[
      (isArabic ? 'آخر ٧ أيام' : 'Last 7 days', stats.week),
      (isArabic ? 'آخر ٣٠ يوم' : 'Last 30 days', stats.month),
      (isArabic ? 'كل الوقت' : 'All time', stats.allTime),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (label, window) in cards) ...[
            SizedBox(
              width: 190,
              child: _SectionCard(
                title: label,
                icon: FakahaniIconKind.coupon,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${adminNumText(window.sales)} '
                      '${isArabic ? 'جنيه' : 'EGP'}',
                      style: context.textStyles.titleLarge,
                    ),
                    Gaps.h4,
                    Text(
                      isArabic
                          ? '${window.orders} طلب · متوسط '
                                '${adminNumText(window.averageOrder)} جنيه'
                          : '${window.orders} orders · avg '
                                '${adminNumText(window.averageOrder)} EGP',
                      style: context.textStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            Gaps.w12,
          ],
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final FakahaniIconKind icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FakahaniIcon(icon),
              Gaps.w8,
              Expanded(
                child: Text(title, style: context.textStyles.titleMedium),
              ),
            ],
          ),
          Gaps.h12,
          child,
        ],
      ),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Text(
        text,
        style: context.textStyles.bodyMedium.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// 7-day sales bar chart drawn with CustomPainter — bars in
/// magenta, today highlighted with the yellow accent, value
/// + weekday labels under each bar. RTL: oldest at the
/// leading edge in Arabic.
class SalesChart extends StatelessWidget {
  const SalesChart({super.key, required this.days, required this.isArabic});

  final List<DaySales> days;
  final bool isArabic;

  static const List<String> _weekdaysAr = <String>[
    'الاتنين',
    'التلات',
    'الأربع',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];
  static const List<String> _weekdaysEn = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final maxSales = days.fold<double>(0, (m, d) => math.max(m, d.sales));
    return Column(
      children: [
        SizedBox(
          height: 150,
          width: double.infinity,
          child: CustomPaint(
            painter: _SalesChartPainter(
              days: days,
              barColor: colors.primary,
              todayColor: colors.accent,
              gridColor: colors.border,
              isRtl: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        ),
        Gaps.h8,
        Row(
          children: [
            for (var i = 0; i < days.length; i++)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      maxSales <= 0 ? '٠' : adminNumText(days[i].sales),
                      style: context.textStyles.bodySmall.copyWith(
                        fontWeight: i == days.length - 1
                            ? FontWeight.w900
                            : FontWeight.w400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      (isArabic
                          ? _weekdaysAr
                          : _weekdaysEn)[days[i].day.weekday - 1],
                      style: context.textStyles.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _SalesChartPainter extends CustomPainter {
  _SalesChartPainter({
    required this.days,
    required this.barColor,
    required this.todayColor,
    required this.gridColor,
    required this.isRtl,
  });

  final List<DaySales> days;
  final Color barColor;
  final Color todayColor;
  final Color gridColor;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;
    final maxSales = days.fold<double>(0, (m, d) => math.max(m, d.sales));
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final slot = size.width / days.length;
    final barWidth = slot * 0.55;
    for (var i = 0; i < days.length; i++) {
      final visualIndex = isRtl ? days.length - 1 - i : i;
      final fraction = maxSales <= 0 ? 0.0 : days[i].sales / maxSales;
      final barHeight = math.max(3.0, size.height * fraction);
      final left = visualIndex * slot + (slot - barWidth) / 2;
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, size.height - barHeight, barWidth, barHeight),
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = i == days.length - 1 ? todayColor : barColor,
      );
    }
  }

  @override
  bool shouldRepaint(_SalesChartPainter oldDelegate) =>
      oldDelegate.days != days ||
      oldDelegate.barColor != barColor ||
      oldDelegate.todayColor != todayColor ||
      oldDelegate.isRtl != isRtl;
}

/// Inventory tab: every product with known/unknown stock,
/// low-stock first, search + one-row stock filter. Editing
/// stays in the products tab; this is the stock watchtower.
class AdminInventoryTab extends StatefulWidget {
  const AdminInventoryTab({super.key, required this.products});

  final List<ProductEntity> products;

  @override
  State<AdminInventoryTab> createState() => _AdminInventoryTabState();
}

class _AdminInventoryTabState extends State<AdminInventoryTab> {
  String _query = '';
  int _filter = 0; // 0 all, 1 low, 2 out, 3 unknown

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final needle = _query.trim().toLowerCase();
    final visible =
        widget.products.where((product) {
          final stock = product.stock;
          final matchesFilter = switch (_filter) {
            1 =>
              stock != null &&
                  stock > 0 &&
                  stock <= DashboardStats.lowStockThreshold,
            2 => stock != null && stock <= 0,
            3 => stock == null,
            _ => true,
          };
          if (!matchesFilter) return false;
          if (needle.isEmpty) return true;
          return '${product.name} ${product.nameAr ?? ''} '
                  '${product.nameEn ?? ''} ${product.code}'
              .toLowerCase()
              .contains(needle);
        }).toList()..sort((a, b) {
          final aStock = a.stock ?? 1 << 30;
          final bStock = b.stock ?? 1 << 30;
          return aStock.compareTo(bStock);
        });
    final labels = isArabic
        ? const <String>['الكل', 'قرب يخلص', 'خلص', 'غير معروف']
        : const <String>['All', 'Low', 'Out', 'Unknown'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: isArabic ? 'دور على منتج' : 'Search products',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        // One equal-width row: all four filters always fully
        // visible in RTL and LTR, nothing clipped at the edge.
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
          child: Row(
            children: [
              for (var i = 0; i < labels.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: SizedBox(
                      width: double.infinity,
                      child: Text(
                        labels[i],
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    labelPadding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    showCheckmark: false,
                    selected: _filter == i,
                    onSelected: (_) => setState(() => _filter = i),
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(
                  child: Text(
                    isArabic ? 'مفيش منتجات مطابقة' : 'No matching products',
                  ),
                )
              : ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final product = visible[index];
                    final stock = product.stock;
                    return ListTile(
                      leading: FakahaniIcon(
                        stock != null && stock <= 0
                            ? FakahaniIconKind.error
                            : stock != null &&
                                  stock <= DashboardStats.lowStockThreshold
                            ? FakahaniIconKind.warning
                            : FakahaniIconKind.check,
                        size: 28,
                      ),
                      title: Text(product.nameFor(isArabic: isArabic)),
                      subtitle: Text(
                        '${product.code} · ${adminNumText(product.price)} '
                        '${isArabic ? 'جنيه' : 'EGP'}'
                        '${product.isActive ? '' : (isArabic ? ' · متوقف' : ''
                                        ' · inactive')}',
                      ),
                      trailing: Text(
                        stock == null
                            ? (isArabic ? 'غير معروف' : 'Unknown')
                            : '$stock',
                        style: context.textStyles.titleMedium.copyWith(
                          color: stock != null && stock <= 0
                              ? context.colors.error
                              : stock != null &&
                                    stock <= DashboardStats.lowStockThreshold
                              ? context.colors.warning
                              : null,
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
