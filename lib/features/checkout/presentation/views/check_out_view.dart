import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/checkout/data/checkout_sync_store.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_slot.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/widgets/custom_secondary_app_bar.dart';
import 'package:fakahani/features/checkout/data/checkout_local_store.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/add_order_cubit_bloc_builder.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/check_out_view_body.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CheckOutView extends StatefulWidget {
  const CheckOutView({super.key, required this.cartEntity});

  final CartEntity cartEntity;

  @override
  State<CheckOutView> createState() => _CheckOutViewState();
}

class _CheckOutViewState extends State<CheckOutView> {
  late final OrderEntity orderEntity;

  @override
  void initState() {
    super.initState();
    // Restore the last delivery slot and the default saved
    // address (both local) so checkout starts prefilled; the
    // user can still change either in its step.
    final savedAddress = SavedAddressesStore().selected;
    orderEntity = OrderEntity(
      userID: getUser().uId,
      widget.cartEntity,
      payWithCash: true,
      shippingAddressEntity:
          savedAddress?.toShippingAddressEntity() ??
              ShippingAddressEntity(),
      deliverySlot: DeliverySlotStore().restore(),
    );
    _pullSyncedPrefs();
  }

  /// Merges the user-document checkout prefs (addresses +
  /// slot) into local storage and prefills the order when
  /// the customer has not typed anything yet. Local copy is
  /// the offline fallback; failures are silent.
  Future<void> _pullSyncedPrefs() async {
    if (!getIt.isRegistered<DatabaseServices>()) return;
    final sync = CheckoutSyncStore(getIt<DatabaseServices>());
    final remote = await sync.pull();
    if (remote.isEmpty) return;
    final addressesStore = SavedAddressesStore();
    final slotStore = DeliverySlotStore();
    final merged = mergeCheckoutPrefs(
      local: CheckoutPrefs(
        addresses: addressesStore.load(),
        selectedAddressId: addressesStore.selectedId,
        deliverySlotId: slotStore.savedId,
      ),
      remote: remote,
    );
    await addressesStore.replaceAll(
      merged.addresses,
      merged.selectedAddressId,
    );
    await slotStore.saveId(merged.deliverySlotId);
    if (!mounted) return;
    setState(() {
      final selected = merged.selectedAddress;
      if (selected != null &&
          !orderEntity.shippingAddressEntity.isComplete) {
        orderEntity.shippingAddressEntity =
            selected.toShippingAddressEntity();
      }
      final slot = DeliverySlots.fromId(merged.deliverySlotId);
      if (slot != null && slot.isAvailableAt(DateTime.now())) {
        orderEntity.deliverySlot = slot;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customSecondaryAppBar(
        context,
        title: context.localization.shipping,
      ),
      body: Provider.value(
        value: orderEntity,
        child: const SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal,
              vertical: AppSpacing.md,
            ),
            child: AddOrderCubitBlocBuilder(child: CheckOutViewBody()),
          ),
        ),
      ),
    );
  }
}
