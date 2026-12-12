import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/widgets/app_section_header.dart';
import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/cart_price_breakdown.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_state.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_checkout_button.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_header.dart';
import 'package:fakahani/features/home/presentation/views/widgets/cart_list_view.dart';
import 'package:fakahani/features/recipes/presentation/cart_recipes_section.dart';
import 'package:fakahani/features/shared_cart/presentation/shared_cart_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';

/// Cart screen: synced quantity counters, remove/clear, honest
/// price breakdown (subtotal + 60 delivery + total), empty state
/// with a browse action, and shimmer/error/offline states.
class CartViewBody extends StatelessWidget {
  const CartViewBody({super.key, this.onBrowse});

  final VoidCallback? onBrowse;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    return BlocConsumer<CartCubit, CartState>(
      listener: (context, state) {
        if (state is CartCleared) {
          context.showSnackBar(localization.cart_cleared);
        } else if (state is CartRemove) {
          context.showSnackBar(localization.product_removed_successfully);
        }
      },
      builder: (context, state) {
        final cubit = context.read<CartCubit>();
        final cart = cubit.cartEntity;
        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageHorizontal,
            vertical: AppSpacing.md,
          ),
          child: Column(
            children: [
              AppSectionHeader(
                title: localization.cart_title,
                actionLabel: cart.cartItems.isEmpty
                    ? null
                    : localization.clear_cart,
                onAction: cart.cartItems.isEmpty
                    ? null
                    : () => _confirmClear(context),
              ),
              Gaps.h16,
              Expanded(child: _body(context, state)),
              if (cart.cartItems.isNotEmpty &&
                  state is! CartLoading &&
                  state is! CartError) ...[
                Gaps.h16,
                const CartCheckoutButton(),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, CartState state) {
    final localization = context.localization;
    final cubit = context.read<CartCubit>();
    final cart = cubit.cartEntity;

    if (state is CartLoading && cart.cartItems.isEmpty) {
      return const _CartSkeleton();
    }
    if (state is CartError && cart.cartItems.isEmpty) {
      final offline = looksLikeOfflineError(state.message);
      return offline
          ? AppStateView.offline(
              title: localization.something_went_wrong,
              message: localization.network_request_failed_message,
              actionLabel: localization.retry,
              onAction: cubit.fetchCart,
            )
          : AppStateView.error(
              title: localization.something_went_wrong,
              message: localization.general_error,
              actionLabel: localization.retry,
              onAction: cubit.fetchCart,
            );
    }
    if (cart.cartItems.isEmpty) {
      return ListView(
        children: [
          SizedBox(
            height: 320,
            child: AppStateView.empty(
              icon: Icons.shopping_cart_outlined,
              title: localization.empty_cart,
              message: localization.empty_cart_message,
              actionLabel: localization.shop_now,
              onAction: onBrowse,
            ),
          ),
          Gaps.h16,
          const SharedCartSection(),
        ],
      );
    }
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: CartHeader(itemCount: cart.totalQuantity)),
        const SliverToBoxAdapter(child: Gaps.h16),
        CartListView(cartItems: cart.cartItems),
        const SliverToBoxAdapter(child: Gaps.h16),
        SliverToBoxAdapter(child: CartPriceBreakdown(cart: cart)),
        const SliverToBoxAdapter(child: Gaps.h16),
        const SliverToBoxAdapter(child: SharedCartSection()),
        const SliverToBoxAdapter(child: Gaps.h16),
        SliverToBoxAdapter(
          child: CartRecipesSection(cartItems: cart.cartItems),
        ),
        const SliverToBoxAdapter(child: Gaps.h8),
      ],
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final localization = context.localization;
    final cubit = context.read<CartCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localization.clear_cart),
        content: Text(localization.clear_cart_confirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localization.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(localization.clear_cart),
          ),
        ],
      ),
    );
    if (confirmed == true) await cubit.clearCart();
  }
}

/// Shimmer rows while the cart loads.
class _CartSkeleton extends StatelessWidget {
  const _CartSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Shimmer.fromColors(
      baseColor: colors.shimmerBase,
      highlightColor: colors.shimmerHighlight,
      child: ListView.separated(
        itemCount: 4,
        separatorBuilder: (_, __) => Gaps.h12,
        itemBuilder: (_, __) => Container(
          height: 96,
          decoration: BoxDecoration(
            color: colors.shimmerBase,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
      ),
    );
  }
}
