import 'dart:async';

import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/core/widgets/products_grid_view.dart';
import 'package:fakahani/features/deals/domain/daily_deals.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Daily deals + hourly deal slot. Only real stored discounts
/// (offerPrice below price, admin-controllable) appear; with
/// none in the data the honest empty state shows and no
/// discount is ever invented. Countdown runs to end of today.
class DailyDealsPage extends StatefulWidget {
  const DailyDealsPage({super.key});

  @override
  State<DailyDealsPage> createState() => _DailyDealsPageState();
}

class _DailyDealsPageState extends State<DailyDealsPage> {
  Timer? _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(title: Text(isArabic ? 'عروض النهاردة' : "Today's deals")),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) {
          if (state is ProductsLoading || state is ProductsInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ProductsError) {
            return AppStateView.error(
              title: context.localization.something_went_wrong,
              message: context.localization.general_error,
              actionLabel: context.localization.retry,
              onAction: () => context.read<ProductsCubit>().getHomeProducts(),
            );
          }
          final products = switch (state) {
            HomeProductsSuccess(:final products) => products,
            ProductsSuccess(:final products) => products,
            _ => const <ProductEntity>[],
          };
          final deals = dailyDeals(products, now: _now);
          final hourly = hourlyDeal(products, now: _now);
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _header(context, isArabic)),
              SliverToBoxAdapter(child: _hourlySlot(context, isArabic, hourly)),
              if (deals.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppStateView.empty(
                    icon: Icons.local_offer_outlined,
                    title: isArabic
                        ? 'لا توجد عروض حقيقية النهاردة'
                        : 'No real deals today',
                    message: isArabic
                        ? 'العروض تظهر هنا فقط عندما يضيف المتجر خصمًا حقيقيًا '
                              'على منتج.'
                        : 'Deals appear here only when the shop adds a real '
                              'discount to a product.',
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageHorizontal,
                      AppSpacing.md,
                      AppSpacing.pageHorizontal,
                      AppSpacing.sm,
                    ),
                    child: Text(
                      isArabic
                          ? 'كل عروض النهاردة (${deals.length})'
                          : "All of today's deals (${deals.length})",
                      style: context.textStyles.titleMedium,
                    ),
                  ),
                ),
                ProductsGridView(products: deals),
                const SliverToBoxAdapter(child: Gaps.h24),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _header(BuildContext context, bool isArabic) {
    final colors = context.colors;
    final countdown = formatCountdown(timeUntilEndOfDay(_now));
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.md,
        AppSpacing.pageHorizontal,
        AppSpacing.sm,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A044E), Color(0xFFA21CAF)],
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          FakahaniIcon(
            FakahaniIconKind.coupon,
            size: 36,
            color: colors.onPrimary,
            accentColor: colors.accent,
          ),
          Gaps.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'عروض النهاردة' : "Today's deals",
                  style: context.textStyles.titleLarge.copyWith(
                    color: colors.onPrimary,
                  ),
                ),
                Text(
                  isArabic
                      ? 'خصومات حقيقية من المتجر • الدفع عند الاستلام'
                      : 'Real shop discounts • Cash on delivery',
                  style: context.textStyles.bodySmall.copyWith(
                    color: colors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                isArabic ? 'ينتهي خلال' : 'Ends in',
                style: context.textStyles.bodySmall.copyWith(
                  color: colors.accent,
                ),
              ),
              Text(
                countdown,
                textDirection: TextDirection.ltr,
                style: context.textStyles.titleMedium.copyWith(
                  color: colors.accent,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _hourlySlot(
    BuildContext context,
    bool isArabic,
    ProductEntity? hourly,
  ) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.sm,
        AppSpacing.pageHorizontal,
        0,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.accent, width: 1.5),
      ),
      child: Row(
        children: [
          FakahaniIcon(
            FakahaniIconKind.loyalty,
            size: 30,
            color: colors.primary,
          ),
          Gaps.w12,
          Expanded(
            child: hourly == null
                ? Text(
                    isArabic
                        ? 'عرض الساعة: لا يوجد عرض ينتهي النهاردة حاليًا'
                        : 'Hourly deal: no deal ends today right now',
                    style: context.textStyles.bodyMedium,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? 'عرض الساعة' : 'Hourly deal',
                        style: context.textStyles.labelLarge.copyWith(
                          color: colors.primary,
                        ),
                      ),
                      Text(
                        '${hourly.nameFor(isArabic: isArabic)} • '
                        '${formatPriceValue(hourly.offerPrice!)} '
                        '${isArabic ? 'بدل' : 'instead of'} '
                        '${formatPriceValue(hourly.price)} '
                        '(${discountPercent(hourly, now: _now)}% '
                        '${isArabic ? 'خصم' : 'off'})',
                        style: context.textStyles.bodyMedium,
                      ),
                    ],
                  ),
          ),
          if (hourly != null)
            Text(
              formatCountdown(hourly.offerEndsAt!.difference(_now)),
              textDirection: TextDirection.ltr,
              style: context.textStyles.titleMedium.copyWith(
                color: colors.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
    );
  }
}
