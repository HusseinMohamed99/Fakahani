import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/logic/product_extras/product_extras.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/custom_secondary_app_bar.dart';
import 'package:fakahani/core/widgets/product_labels.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Weekly basket screen: stored baskets from Firestore when
/// present, otherwise one basket composed from the real
/// best-selling/featured catalogue at real prices (labeled).
/// Adding a basket merges quantities into the cart; checkout
/// then uses the existing slot selection. Empty/error/offline
/// states come from the catalogue load.
class WeeklyBasketView extends StatelessWidget {
  const WeeklyBasketView({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    return Scaffold(
      appBar: customSecondaryAppBar(
        context,
        title: localization.weekly_basket,
      ),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) {
          if (state is ProductsError) {
            final offline = looksLikeOfflineError(state.message);
            return offline
                ? AppStateView.offline(
                    title: localization.something_went_wrong,
                    message:
                        localization.network_request_failed_message,
                    actionLabel: localization.retry,
                    onAction: () => context
                        .read<ProductsCubit>()
                        .getHomeProducts(),
                  )
                : AppStateView.error(
                    title: localization.something_went_wrong,
                    message: localization.general_error,
                    actionLabel: localization.retry,
                    onAction: () => context
                        .read<ProductsCubit>()
                        .getHomeProducts(),
                  );
          }
          if (state is! HomeProductsSuccess) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          final baskets = basketsToShow(
            stored: state.baskets,
            bestSelling: state.bestSellingProducts,
            products: state.products,
          );
          if (baskets.isEmpty) {
            return AppStateView.empty(
              title: localization.no_basket_available,
              actionLabel: localization.retry,
              onAction: () =>
                  context.read<ProductsCubit>().getHomeProducts(),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: baskets.length,
            separatorBuilder: (context, index) => Gaps.h16,
            itemBuilder: (context, index) =>
                _BasketDetails(basket: baskets[index]),
          );
        },
      ),
    );
  }
}

class _BasketDetails extends StatelessWidget {
  const _BasketDetails({required this.basket});

  final ResolvedBasket basket;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    final name = basket.basket.nameFor(
          isArabic: isArabicLocale(context),
        ) ??
        localization.weekly_basket;
    final storedPrice = basket.basket.price;
    final priceDiffers = storedPrice != null &&
        (storedPrice - basket.itemsTotal).abs() > 0.01;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(AppRadius.xxl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: context.textStyles.titleLarge),
          Gaps.h4,
          Text(
            basket.basket.isFallback
                ? localization.basket_fallback_note
                : localization.weekly_basket_subtitle,
            style: context.textStyles.bodyMedium.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          Gaps.h16,
          for (final line in basket.lines) ...[
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: CustomCachedNetworkImageWidget(
                      imageURL: line.product.imageURL,
                    ),
                  ),
                ),
                Gaps.w12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.product.name,
                        style: context.textStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${localization.quantity}: ${line.quantity}'
                        ' · ${formatPriceValue(effectivePrice(line.product))} '
                        '${localization.egp} '
                        '${perUnitLabel(context, line.product.defaultUnit)}',
                        style: context.textStyles.bodySmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${formatPriceValue(effectivePrice(line.product) * line.quantity)} '
                  '${localization.egp}',
                  style: context.textStyles.labelLarge,
                ),
              ],
            ),
            Gaps.h12,
          ],
          if (basket.missingCodes.isNotEmpty) ...[
            Text(
              '${localization.basket_missing_items}: '
              '${basket.missingCodes.length}',
              style: context.textStyles.bodySmall.copyWith(
                color: colors.error,
              ),
            ),
            Gaps.h8,
          ],
          const Divider(),
          if (priceDiffers) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(localization.basket_stored_price),
                Text(
                  '${formatPriceValue(storedPrice!)} '
                  '${localization.egp}',
                ),
              ],
            ),
            Gaps.h4,
            Text(
              localization.basket_price_note,
              style: context.textStyles.bodySmall.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            Gaps.h8,
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                localization.basket_items_total,
                style: context.textStyles.titleMedium,
              ),
              Text(
                '${formatPriceValue(basket.itemsTotal)} '
                '${localization.egp}',
                style: context.textStyles.price.copyWith(
                  color: colors.primary,
                ),
              ),
            ],
          ),
          Gaps.h16,
          AppButton.primary(
            key: const ValueKey('basket-add-and-checkout'),
            label: localization.add_basket_to_cart,
            icon: Icons.shopping_basket_outlined,
            onPressed: () async {
              final added =
                  await context.read<CartCubit>().addBasket(basket);
              if (!context.mounted || added == 0) return;
              context.showSnackBar(localization.basket_added);
              context.pushNamed(Routes.cartView);
            },
          ),
        ],
      ),
    );
  }
}
