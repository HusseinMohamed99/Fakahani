import 'dart:async';

import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/entities/product_options.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/logic/product_extras/product_extras.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:fakahani/core/widgets/app_snackbar.dart';
import 'package:fakahani/core/widgets/app_section_header.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/product_labels.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/notifications/data/stock_alert_store.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_state.dart';
import 'package:fakahani/core/widgets/scrollable_choice_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Product details: single hero image (the data carries one
/// image URL), badges from real flags, rating summary,
/// weight/unit + nutrition info, description, reviews with a
/// link into the existing review flow, favorite toggle, and
/// a quantity counter feeding add-to-cart.
class ProductsDetailsViewBody extends StatefulWidget {
  const ProductsDetailsViewBody({super.key, required this.productEntity});
  final ProductEntity productEntity;

  @override
  State<ProductsDetailsViewBody> createState() =>
      _ProductsDetailsViewBodyState();
}

class _ProductsDetailsViewBodyState extends State<ProductsDetailsViewBody> {
  int _quantity = 1;
  late bool _isFavorite;

  /// Back-in-stock alert state (Stage 4): null while the
  /// stored alert is still being read.
  bool? _stockAlertSet;
  bool _stockAlertBusy = false;

  StockAlertStore get _stockAlertStore => getIt.isRegistered<StockAlertStore>()
      ? getIt<StockAlertStore>()
      : StockAlertStore(
          getIt.isRegistered<DatabaseServices>()
              ? getIt<DatabaseServices>()
              : null,
        );
  RipenessChoice _ripeness = RipenessChoice.readyToEat;
  ProductUnit? _unit;

  ProductEntity get product => widget.productEntity;

  /// Sticky bottom bar height (vertical padding + 54 CTA) plus
  /// breathing room, so snackbars sit fully above quantity and
  /// add-to-cart controls.
  static const double _detailsBarClearance = 54 + 24 + 24;

  /// Known stock 0 = out of stock; unknown stock is
  /// unlimited (historic 99 cap for the stepper only).
  bool get _isOutOfStock => product.stock != null && product.stock! <= 0;

  int get _maxQuantity {
    final stock = product.stock;
    if (stock == null) return 99;
    return stock < 1 ? 1 : stock;
  }

  @override
  void initState() {
    super.initState();
    _isFavorite = product.isFavorite;
    if (_isOutOfStock) unawaited(_loadStockAlert());
  }

  Future<void> _loadStockAlert() async {
    final set = await _stockAlertStore.hasAlert(product.code);
    if (mounted) setState(() => _stockAlertSet = set);
  }

  Future<void> _toggleStockAlert() async {
    if (_stockAlertBusy) return;
    final isArabic = isArabicLocale(context);
    setState(() => _stockAlertBusy = true);
    try {
      if (_stockAlertSet == true) {
        await _stockAlertStore.remove(product.code);
        if (!mounted) return;
        setState(() => _stockAlertSet = false);
        context.showSnackBar(
          isArabic ? 'اتلغى تنبيه التوفر' : 'Back-in-stock alert cancelled',
        );
      } else {
        final result = await _stockAlertStore.add(product);
        if (!mounted) return;
        setState(() => _stockAlertSet = true);
        context.showSuccessSnackBar(
          result == StockAlertSaveResult.savedToAccount
              ? (isArabic
                    ? 'تمام، هنبلغك أول ما يرجع متوفر'
                    : "Done — we'll tell you as soon as it's back")
              : (isArabic
                    ? 'اتحفظ التنبيه على جهازك، وهنبلغك هنا أول ما يرجع متوفر'
                    : 'Alert saved on this device — we will tell '
                          'you here as soon as it is back'),
        );
      }
    } finally {
      if (mounted) setState(() => _stockAlertBusy = false);
    }
  }

  void _toggleFavorite() {
    final current = product.copyWith(isFavorite: _isFavorite);
    setState(() => _isFavorite = !_isFavorite);
    context.read<ProductsCubit>().toggleFavorite(current);
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    return BlocListener<ProductsCubit, ProductsState>(
      listener: (context, state) {
        if (state is ProductsError) {
          setState(() => _isFavorite = !_isFavorite);
          AppSnackbar.error(
            context,
            localization.general_error,
            bottomClearance: _detailsBarClearance,
          );
        }
      },
      child: BlocListener<CartCubit, CartState>(
        listener: (context, state) {
          if (state is CartUpdated) {
            AppSnackbar.success(
              context,
              localization.product_added_successfully,
              bottomClearance: _detailsBarClearance,
            );
          }
        },
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
                children: [
                  _hero(context),
                  Gaps.h16,
                  Text(
                    product.nameFor(isArabic: isArabicLocale(context)),
                    style: context.textStyles.headlineMedium,
                  ),
                  Gaps.h8,
                  _ratingRow(context),
                  Gaps.h12,
                  _priceRow(context),
                  if (harvestOriginLabel(context, product) != null) ...[
                    Gaps.h8,
                    Row(
                      children: [
                        Icon(
                          Icons.eco_outlined,
                          size: 18,
                          color: colors.primary,
                        ),
                        Gaps.w4,
                        Expanded(
                          child: Text(
                            harvestOriginLabel(context, product)!,
                            style: context.textStyles.bodyMedium.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (offerCountdownLabel(context, product) != null) ...[
                    Gaps.h8,
                    Row(
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          size: 18,
                          color: colors.primary,
                        ),
                        Gaps.w4,
                        Text(
                          offerCountdownLabel(context, product)!,
                          style: context.textStyles.bodyMedium.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                  Gaps.h20,
                  _choicesSection(context),
                  _infoTiles(context),
                  if (product.description.trim().isNotEmpty) ...[
                    Gaps.h24,
                    AppSectionHeader(title: localization.description),
                    Gaps.h8,
                    Text(
                      product.description,
                      style: context.textStyles.bodyLarge.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  Gaps.h24,
                  _tipsSection(context),
                  Gaps.h24,
                  _reviewsSection(context),
                  Gaps.h24,
                ],
              ),
            ),
            _bottomBar(context),
          ],
        ),
      ),
    );
  }

  ProductUnit get _selectedUnit => _unit ?? product.defaultUnit;

  double get _selectedUnitPrice => priceForUnit(product, _selectedUnit);

  Widget _priceRow(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    final options = unitPriceOptions(product);
    final offerLive =
        hasActiveOffer(product) && effectivePrice(product) < product.price;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xxs,
      children: [
        Text(
          '${formatPriceValue(_selectedUnitPrice)} '
          '${localization.egp}',
          style: context.textStyles.price.copyWith(
            color: colors.primary,
            fontSize: 22,
          ),
        ),
        if (offerLive)
          Text(
            '${formatPriceValue(product.price)} '
            '${localization.egp}',
            style: context.textStyles.bodyMedium.copyWith(
              color: colors.onSurfaceVariant,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        Text(
          options.length > 1
              ? perUnitLabel(context, _selectedUnit)
              // Legacy 1-gram default is not real data: per-kg only.
              : product.uintAmount > 1
              ? '/ ${localization.kilo} · '
                    '${product.uintAmount} ${localization.grams}'
              : '/ ${localization.kilo}',
          style: context.textStyles.bodyMedium.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        if (options.length == 1 &&
            (product.pricePerKg != null || product.pricePerPiece != null))
          Text(
            perUnitLabel(context, options.first.unit),
            style: context.textStyles.bodyMedium.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  /// Unit choice (only when both prices are stored) and
  /// ripeness choice; both are stored on the cart line.
  Widget _choicesSection(BuildContext context) {
    final localization = context.localization;
    final options = unitPriceOptions(product);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (options.length > 1) ...[
          Text(localization.unit_choice, style: context.textStyles.titleMedium),
          Gaps.h8,
          ScrollableChoiceRow(
            spacing: AppSpacing.sm,
            children: [
              for (final option in options)
                ChoiceChip(
                  key: ValueKey('unit-${option.unit.name}'),
                  label: Text(
                    '${unitLabel(context, option.unit)} · '
                    '${formatPriceValue(option.price)} '
                    '${localization.egp}',
                  ),
                  selected: _selectedUnit == option.unit,
                  onSelected: (_) => setState(() => _unit = option.unit),
                ),
            ],
          ),
          Gaps.h16,
        ],
        Text(
          localization.ripeness_choice,
          style: context.textStyles.titleMedium,
        ),
        Gaps.h8,
        ScrollableChoiceRow(
          spacing: AppSpacing.sm,
          children: [
            for (final choice in RipenessChoice.values)
              ChoiceChip(
                key: ValueKey('ripeness-${choice.name}'),
                label: Text(ripenessLabel(context, choice)),
                selected: _ripeness == choice,
                onSelected: (_) => setState(() => _ripeness = choice),
              ),
          ],
        ),
        Gaps.h20,
      ],
    );
  }

  Widget _tipsSection(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    Widget tip(IconData icon, String title, String body) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colors.primary),
            Gaps.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.textStyles.labelLarge),
                  Gaps.h4,
                  Text(
                    body,
                    style: context.textStyles.bodyMedium.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        tip(
          Icons.eco_outlined,
          localization.ripeness_tip,
          ripenessTipLabel(context, product),
        ),
        Gaps.h12,
        tip(
          Icons.kitchen_outlined,
          localization.storage_tip,
          storageTipLabel(context, product),
        ),
      ],
    );
  }

  Widget _hero(BuildContext context) {
    final colors = context.colors;
    final localization = context.localization;
    return Stack(
      children: [
        AspectRatio(
          aspectRatio: 4 / 3,
          child: CustomCachedNetworkImageWidget(
            imageURL: product.imageURL,
            width: double.infinity,
            memCacheWidth: 1200,
            height: double.infinity,
            borderRadius: BorderRadius.circular(AppRadius.xxl),
          ),
        ),
        PositionedDirectional(
          top: AppSpacing.sm,
          start: AppSpacing.sm,
          child: Wrap(
            spacing: AppSpacing.xs,
            children: [
              if (product.isFeaturedItem) _Badge(label: localization.featured),
              if (product.isOrganic) _Badge(label: localization.organic),
            ],
          ),
        ),
        PositionedDirectional(
          top: AppSpacing.xs,
          end: AppSpacing.xs,
          child: Material(
            color: colors.surface,
            shape: const CircleBorder(),
            child: IconButton(
              onPressed: _toggleFavorite,
              icon: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                color: colors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _ratingRow(BuildContext context) {
    final summary = productRatingSummary(product);
    final colors = context.colors;
    return Row(
      children: [
        _Stars(rating: summary.average),
        Gaps.w8,
        Text(
          summary.average.toStringAsFixed(1),
          style: context.textStyles.labelLarge,
        ),
        Gaps.w4,
        Text(
          '(${summary.count})',
          style: context.textStyles.bodyMedium.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _infoTiles(BuildContext context) {
    final localization = context.localization;
    // Only meaningful stored values are shown: seeded
    // products without weight/calories/shelf-life data
    // (0, or the legacy 1-gram default) hide those tiles
    // instead of displaying nonsense next to kg pricing.
    final tiles = <(IconData, String, String)>[
      if (product.uintAmount > 1)
        (
          Icons.scale_outlined,
          '${product.uintAmount} ${localization.grams}',
          localization.weight,
        ),
      if (product.numberOfCalories > 0)
        (
          Icons.local_fire_department_outlined,
          '${product.numberOfCalories}',
          localization.calories,
        ),
      if (product.expiryMonth > 0)
        (
          Icons.schedule_outlined,
          '${product.expiryMonth} ${localization.months}',
          localization.expiry,
        ),
      (
        Icons.eco_outlined,
        product.isOrganic ? localization.organic : localization.not_organic,
        localization.organic,
      ),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 76,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
      ),
      itemCount: tiles.length,
      itemBuilder: (context, index) {
        final (icon, value, label) = tiles[index];
        return _InfoTile(icon: icon, value: value, label: label);
      },
    );
  }

  Widget _reviewsSection(BuildContext context) {
    final localization = context.localization;
    final summary = productRatingSummary(product);
    final reviews = product.visibleReviews;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: localization.review,
          actionLabel: localization.see_all_reviews,
          onAction: () {
            context.pushNamed(Routes.reviewView, arguments: product);
          },
        ),
        Gaps.h12,
        Row(
          children: [
            Text(
              summary.average.toStringAsFixed(1),
              style: context.textStyles.displayLarge.copyWith(
                color: context.colors.primary,
              ),
            ),
            Gaps.w12,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Stars(rating: summary.average),
                Gaps.h4,
                Text(
                  '${summary.count} ${localization.results}',
                  style: context.textStyles.bodyMedium.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        if (reviews.isNotEmpty) ...[
          Gaps.h16,
          for (var star = 5; star >= 1; star--)
            _DistributionRow(
              star: star,
              count: summary.distribution[star] ?? 0,
              total: summary.count,
            ),
          Gaps.h16,
          for (final review in reviews.take(3)) _ReviewTile(review: review),
        ] else ...[
          Gaps.h12,
          Text(
            localization.no_reviews_yet,
            style: context.textStyles.bodyMedium.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
        Gaps.h16,
        AppButton.outlined(
          label: localization.write_review,
          icon: Icons.rate_review_outlined,
          onPressed: () {
            context.pushNamed(Routes.reviewView, arguments: product);
          },
        ),
      ],
    );
  }

  Widget _bottomBar(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    final total = _selectedUnitPrice * _quantity;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.sm,
        AppSpacing.pageHorizontal,
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: _isOutOfStock
            ? AppButton.primary(
                key: const ValueKey('notify-me-button'),
                label: _stockAlertSet == true
                    ? (isArabicLocale(context)
                          ? 'هنبلغك لما يرجع — دوس للإلغاء'
                          : "We'll notify you — tap to cancel")
                    : (isArabicLocale(context)
                          ? 'بلغني لما يرجع متوفر'
                          : 'Notify me when back in stock'),
                icon: _stockAlertSet == true
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_outlined,
                isLoading: _stockAlertBusy || _stockAlertSet == null,
                onPressed: _toggleStockAlert,
              )
            : Row(
                children: [
                  _QuantityCounter(
                    quantity: _quantity,
                    onDecrement: _quantity > 1
                        ? () => setState(() => _quantity--)
                        : null,
                    onIncrement: _quantity < _maxQuantity
                        ? () => setState(() => _quantity++)
                        : null,
                  ),
                  Gaps.w12,
                  Expanded(
                    child: AppButton.primary(
                      label:
                          '${localization.add_to_cart} · '
                          '${formatPriceValue(total)} '
                          '${localization.egp}',
                      icon: Icons.shopping_cart_outlined,
                      onPressed: () {
                        context.read<CartCubit>().addProductWithQuantity(
                          product,
                          _quantity,
                          ripeness: _ripeness,
                          unit: _selectedUnit,
                          unitPrice: _selectedUnitPrice,
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: colors.accent,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: context.textStyles.bodySmall.copyWith(
          color: colors.onAccent,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star
                : (rating >= i - 0.5 ? Icons.star_half : Icons.star_border),
            size: 18,
            color: context.colors.accent,
          ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Icon(icon, color: colors.primary, size: 26),
          Gaps.w8,
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.labelLarge,
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DistributionRow extends StatelessWidget {
  const _DistributionRow({
    required this.star,
    required this.count,
    required this.total,
  });

  final int star;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      child: Row(
        children: [
          Text('$star', style: context.textStyles.bodySmall),
          Gaps.w4,
          Icon(Icons.star, size: 14, color: colors.accent),
          Gaps.w8,
          Expanded(
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : count / total,
              minHeight: 8,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              color: colors.primary,
              backgroundColor: colors.surfaceVariant,
            ),
          ),
          Gaps.w8,
          Text('$count', style: context.textStyles.bodySmall),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final ReviewEntity review;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: colors.primaryContainer,
                child: review.image.trim().isEmpty
                    ? Icon(
                        Icons.person_outline,
                        color: colors.primary,
                        size: 20,
                      )
                    : ClipOval(
                        child: CustomCachedNetworkImageWidget(
                          imageURL: review.image,
                          width: 36,
                          height: 36,
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
              ),
              Gaps.w8,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.labelLarge,
                    ),
                    if (review.date.trim().isNotEmpty)
                      Text(
                        review.date,
                        style: context.textStyles.bodySmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              _Stars(rating: review.ratting.toDouble()),
            ],
          ),
          if (review.reviewDescription.trim().isNotEmpty) ...[
            Gaps.h8,
            Text(
              review.reviewDescription,
              style: context.textStyles.bodyMedium,
            ),
          ],
          if (review.photoUrl != null) ...[
            Gaps.h8,
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox(
                height: 160,
                width: double.infinity,
                child: CustomCachedNetworkImageWidget(
                  imageURL: review.photoUrl,
                  width: double.infinity,
                  height: 160,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuantityCounter extends StatelessWidget {
  const _QuantityCounter({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onDecrement,
            icon: const Icon(Icons.remove),
            color: colors.primary,
            tooltip: context.localization.decrease_quantity,
          ),
          Text('$quantity', style: context.textStyles.titleMedium),
          IconButton(
            onPressed: onIncrement,
            icon: const Icon(Icons.add),
            color: colors.primary,
            tooltip: context.localization.increase_quantity,
          ),
        ],
      ),
    );
  }
}
