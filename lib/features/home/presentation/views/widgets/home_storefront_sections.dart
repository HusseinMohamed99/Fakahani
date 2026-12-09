import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/product_labels.dart';
import 'package:fakahani/core/widgets/product_grid_skeleton.dart';
import 'package:fakahani/core/widgets/storefront_product_card.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Horizontal product row shared by the home sections
/// (best-selling, today's harvest, seasonal offers) with the
/// same cart/favorite wiring as the grid.
class HomeProductRow extends StatelessWidget {
  const HomeProductRow({
    super.key,
    required this.products,
    this.offersCountdown = false,
  });

  final List<ProductEntity> products;

  /// Offers row: subtitle shows the real countdown instead of
  /// harvest/origin.
  final bool offersCountdown;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ProductGridLayout.mainAxisExtent,
      child: BlocBuilder<CartCubit, CartState>(
        builder: (context, cartState) {
          final cartCubit = context.read<CartCubit>();
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (context, index) => Gaps.w12,
            itemBuilder: (context, index) {
              final product = products[index];
              return SizedBox(
                width: 168,
                child: StorefrontProductCard(
                  product: product,
                  quantity: cartCubit.getQuantityOf(product),
                  subtitleOverride: offersCountdown
                      ? offerCountdownLabel(context, product)
                      : null,
                  onTap: () {
                    context.pushNamed(
                      Routes.productDetailsView,
                      arguments: product,
                    );
                  },
                  onAdd: () => cartCubit.addProduct(product),
                  onIncrement: () {
                    final item =
                        cartCubit.cartEntity.getCartItem(product);
                    if (item != null) {
                      cartCubit.increaseQuantity(item);
                    }
                  },
                  onDecrement: () {
                    final item =
                        cartCubit.cartEntity.getCartItem(product);
                    if (item != null) {
                      cartCubit.decreaseQuantity(item);
                    }
                  },
                  onFavorite: () {
                    context
                        .read<ProductsCubit>()
                        .toggleFavorite(product);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Weekly basket card on home: real items, real total, one
/// tap adds the whole basket (quantities merge), tapping the
/// card opens the basket screen. A composed fallback basket
/// is labeled as such; no discount is invented.
class WeeklyBasketCard extends StatelessWidget {
  const WeeklyBasketCard({super.key, required this.basket});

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
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.xxl),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.pushNamed(Routes.weeklyBasketView),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            border: Border.all(color: colors.border),
            borderRadius: BorderRadius.circular(AppRadius.xxl),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius:
                          BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(
                      Icons.shopping_basket_outlined,
                      color: colors.primary,
                    ),
                  ),
                  Gaps.w12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: context.textStyles.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          localization.weekly_basket_subtitle,
                          style: context.textStyles.bodySmall
                              .copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Gaps.h12,
              SizedBox(
                height: 56,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: basket.lines.length,
                  separatorBuilder: (context, index) => Gaps.w8,
                  itemBuilder: (context, index) {
                    final line = basket.lines[index];
                    return ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppRadius.md),
                      child: SizedBox(
                        width: 56,
                        height: 56,
                        child: CustomCachedNetworkImageWidget(
                          imageURL: line.product.imageURL,
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (basket.basket.isFallback) ...[
                Gaps.h8,
                Text(
                  localization.basket_fallback_note,
                  style: context.textStyles.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
              Gaps.h12,
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (storedPrice != null &&
                            (storedPrice - basket.itemsTotal).abs() >
                                0.01)
                          Text(
                            '${localization.basket_stored_price}: '
                            '${formatPriceValue(storedPrice)} '
                            '${localization.egp}',
                            style: context.textStyles.bodySmall
                                .copyWith(
                              color: colors.onSurfaceVariant,
                            ),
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
                  ),
                  FilledButton.icon(
                    key: const ValueKey('add-basket-to-cart'),
                    onPressed: () async {
                      final added = await context
                          .read<CartCubit>()
                          .addBasket(basket);
                      if (!context.mounted || added == 0) return;
                      context.showSnackBar(
                        localization.basket_added,
                      );
                    },
                    icon: const Icon(
                      Icons.add_shopping_cart_outlined,
                      size: 18,
                    ),
                    label: Text(localization.add_basket_to_cart),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
