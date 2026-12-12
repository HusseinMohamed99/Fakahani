import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/remote_config/remote_config_service.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_cubit.dart';
import 'package:fakahani/features/checkout/presentation/logic/order_cubit/order_state.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/check_out_steps.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/check_out_steps_page_view.dart';
import 'package:fakahani/features/home/domain/repos/cart_repo.dart';
import 'package:fakahani/features/storefront/data/storefront_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Three checkout steps: shipping (cash + slot), address
/// (saved or new), summary. The final button places the order
/// through the existing [OrderCubit].
class CheckOutViewBody extends StatefulWidget {
  const CheckOutViewBody({super.key});

  @override
  State<CheckOutViewBody> createState() => _CheckOutViewBodyState();
}

class _CheckOutViewBodyState extends State<CheckOutViewBody> {
  late final PageController pageController;
  final ValueNotifier<AutovalidateMode> valueNotifier = ValueNotifier(
    AutovalidateMode.disabled,
  );
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  int currentStepPage = 0;

  @override
  void initState() {
    super.initState();
    pageController = PageController();
    pageController.addListener(() {
      final page = pageController.page?.round() ?? 0;
      if (page != currentStepPage && mounted) {
        setState(() => currentStepPage = page);
      }
    });
  }

  @override
  void dispose() {
    pageController.dispose();
    valueNotifier.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeIn,
    );
  }

  bool _validateAddress() {
    final form = formKey.currentState;
    if (form == null) {
      // Address step was never built (jumped from step 1):
      // send the user there instead of crashing.
      _goTo(1);
      return false;
    }
    if (form.validate()) {
      form.save();
      return true;
    }
    valueNotifier.value = AutovalidateMode.always;
    return false;
  }

  Future<void> _placeOrder() async {
    final order = context.read<OrderEntity>();
    if (order.cartEntity.cartItems.isEmpty) {
      context.showSnackBar(context.localization.empty_cart);
      return;
    }
    final gift = validateGift(
      isGift: order.isGift,
      recipientName: order.giftRecipientName,
    );
    if (gift == GiftStatus.recipientRequired) {
      context.showSnackBar(context.localization.gift_recipient_required);
      return;
    }
    // Known-stock guard: never place an order for more than
    // exists (stock may have dropped since adding).
    if (order.cartEntity.hasOutOfStockLine ||
        order.cartEntity.overStockLines.isNotEmpty) {
      context.showSnackBar(context.localization.out_of_stock);
      return;
    }
    // Minimum order: Remote Config when set (> 0), else the
    // admin in-app setting; breakdown showed the remainder.
    final storeMinOrder = getIt.isRegistered<StorefrontStore>()
        ? await getIt<StorefrontStore>().loadMinOrderEgp()
        : 0.0;
    if (!mounted) return;
    final minOrder = effectiveMinOrderEgp(
      remoteConfigValue: RemoteConfigService.config.value.minOrderEgp,
      storeValue: storeMinOrder,
    );
    final remaining = order.cartEntity.remainingForMinimumOrder(minOrder);
    if (minOrder > 0 && remaining > 0) {
      context.showSnackBar(
        '${context.localization.min_order_remaining_prefix} '
        '${formatPriceValue(remaining)} '
        '${context.localization.egp} '
        '${context.localization.min_order_remaining_suffix}',
      );
      return;
    }
    // Zone slot guard: a zone that defines slots only accepts
    // those slots; never place an order for a time the zone
    // does not deliver in.
    final zone = order.deliveryZone;
    final slot = order.deliverySlot;
    if (zone != null &&
        zone.slots.isNotEmpty &&
        (slot == null || !zone.allowsSlot(slot.id))) {
      final isArabic = Localizations.localeOf(context).languageCode == 'ar';
      context.showSnackBar(
        isArabic
            ? 'اختار ميعاد توصيل متاح لمنطقتك أو غيّر المنطقة'
            : 'Pick a delivery time available for your zone, '
                  'or choose another zone',
      );
      _goTo(0);
      return;
    }
    if (!order.shippingAddressEntity.isComplete) {
      context.showSnackBar(context.localization.required_field);
      _goTo(1);
      return;
    }
    // Cash on delivery only.
    order.payWithCash = true;
    final cubit = context.read<OrderCubit>();
    await cubit.addOrder(orderEntity: order);
    if (cubit.state is AddOrderSuccess) {
      // The order is placed; clear the persisted cart so the
      // same items are not ordered twice. The cart tab refetches
      // on open, so its local state reconciles then.
      try {
        await getIt<CartRepo>().clearCart();
      } catch (_) {
        // Non-fatal: the order itself already succeeded.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    return Column(
      children: [
        CheckOutSteps(
          currentStepPage: currentStepPage,
          pageController: pageController,
          onStepChanged: (index) {
            if (index <= currentStepPage) {
              _goTo(index);
            } else if (index == 1) {
              _goTo(1);
            } else if (_validateAddress()) {
              _goTo(2);
            }
          },
        ),
        Gaps.h16,
        Expanded(
          child: CheckoutStepsPageView(
            pageController: pageController,
            formKey: formKey,
            valueListenable: valueNotifier,
          ),
        ),
        Gaps.h16,
        BlocBuilder<OrderCubit, OrderState>(
          builder: (context, state) {
            return AppButton.primary(
              label: currentStepPage == 2
                  ? localization.confirm_order
                  : localization.next,
              isLoading: state is AddOrderLoading,
              onPressed: () {
                if (currentStepPage == 0) {
                  _goTo(1);
                } else if (currentStepPage == 1) {
                  if (_validateAddress()) _goTo(2);
                } else {
                  _placeOrder();
                }
              },
            );
          },
        ),
      ],
    );
  }
}
