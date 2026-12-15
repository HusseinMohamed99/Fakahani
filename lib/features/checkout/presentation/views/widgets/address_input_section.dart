import 'dart:async';

import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/helpers/validations/validation_manager.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:fakahani/core/widgets/app_section_header.dart';
import 'package:fakahani/core/widgets/app_text_field.dart';
import 'package:fakahani/features/checkout/data/checkout_local_store.dart';
import 'package:fakahani/features/checkout/data/checkout_sync_store.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/saved_address.dart';
import 'package:fakahani/features/checkout/presentation/views/saved_addresses_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// Step 2: delivery address. Pick a saved address (fills the
/// form and the order), edit it, or type a new one and save it
/// locally for next time. Name/phone/address/city are required.
class AddressInputSection extends StatefulWidget {
  const AddressInputSection({
    super.key,
    required this.formKey,
    required this.valueListenable,
  });

  final GlobalKey<FormState> formKey;
  final ValueListenable<AutovalidateMode> valueListenable;

  @override
  State<AddressInputSection> createState() => _AddressInputSectionState();
}

class _AddressInputSectionState extends State<AddressInputSection>
    with AutomaticKeepAliveClientMixin {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _floor = TextEditingController();
  final _floorDetails = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _fillFromEntity();
  }

  void _fillFromEntity() {
    final entity = context.read<OrderEntity>().shippingAddressEntity;
    _name.text = entity.name ?? '';
    _email.text = entity.email ?? '';
    _phone.text = entity.phone ?? '';
    _address.text = entity.address ?? '';
    _city.text = entity.city ?? '';
    _floor.text = entity.floar ?? '';
    _floorDetails.text = entity.floarDetails ?? '';
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _email,
      _phone,
      _address,
      _city,
      _floor,
      _floorDetails,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickSavedAddress() async {
    final picked = await Navigator.of(context).push<SavedAddress>(
      MaterialPageRoute(builder: (_) => const SavedAddressesView(picker: true)),
    );
    if (picked == null || !mounted) return;
    context.read<OrderEntity>().shippingAddressEntity = picked
        .toShippingAddressEntity();
    setState(_fillFromEntity);
  }

  Future<void> _saveCurrentAddress() async {
    final localization = context.localization;
    if (!(widget.formKey.currentState?.validate() ?? false)) {
      context.showSnackBar(localization.required_field);
      return;
    }
    widget.formKey.currentState?.save();
    final store = SavedAddressesStore();
    final address = SavedAddress(
      id: const Uuid().v4(),
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      city: _city.text.trim(),
      email: _email.text.trim(),
      floor: _floor.text.trim(),
      floorDetails: _floorDetails.text.trim(),
    );
    final alreadySaved = store.load().any(
      (item) =>
          item.name == address.name &&
          item.phone == address.phone &&
          item.address == address.address &&
          item.city == address.city,
    );
    if (!alreadySaved) {
      await store.add(address);
      await store.select(address.id);
      if (getIt.isRegistered<DatabaseServices>()) {
        unawaited(
          CheckoutSyncStore(getIt<DatabaseServices>()).push(
            CheckoutPrefs(
              addresses: store.load(),
              selectedAddressId: store.selectedId,
              deliverySlotId: DeliverySlotStore().savedId,
            ),
          ),
        );
      }
    }
    if (mounted) context.showSnackBar(localization.address_saved);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final localization = context.localization;
    String? required(String? value) => (value == null || value.trim().isEmpty)
        ? localization.required_field
        : null;
    return ValueListenableBuilder<AutovalidateMode>(
      valueListenable: widget.valueListenable,
      builder: (context, autovalidate, _) => Form(
        key: widget.formKey,
        autovalidateMode: autovalidate,
        child: ListView(
          children: [
            AppSectionHeader(title: localization.address),
            Gaps.h12,
            AppButton.outlined(
              label: localization.choose_saved_address,
              icon: Icons.location_on_outlined,
              onPressed: _pickSavedAddress,
            ),
            Gaps.h16,
            AppTextField(
              controller: _name,
              labelText: localization.full_name,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              validator: required,
              onSaved: (value) =>
                  context.read<OrderEntity>().shippingAddressEntity.name = value
                      ?.trim(),
            ),
            Gaps.h12,
            AppTextField(
              controller: _phone,
              labelText: localization.phone_number,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  ValidationManager.phoneValidator(context, value),
              onSaved: (value) =>
                  context.read<OrderEntity>().shippingAddressEntity.phone =
                      value?.trim(),
            ),
            Gaps.h12,
            AppTextField(
              controller: _address,
              labelText: localization.address,
              keyboardType: TextInputType.streetAddress,
              textInputAction: TextInputAction.next,
              validator: required,
              onSaved: (value) =>
                  context.read<OrderEntity>().shippingAddressEntity.address =
                      value?.trim(),
            ),
            Gaps.h12,
            AppTextField(
              controller: _city,
              labelText: localization.city,
              textInputAction: TextInputAction.next,
              validator: required,
              onSaved: (value) =>
                  context.read<OrderEntity>().shippingAddressEntity.city = value
                      ?.trim(),
            ),
            Gaps.h12,
            AppTextField(
              controller: _email,
              labelText: localization.email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onSaved: (value) =>
                  context.read<OrderEntity>().shippingAddressEntity.email =
                      value?.trim(),
            ),
            Gaps.h12,
            AppTextField(
              controller: _floor,
              labelText: localization.floor_number,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              onSaved: (value) =>
                  context.read<OrderEntity>().shippingAddressEntity.floar =
                      value?.trim(),
            ),
            Gaps.h12,
            AppTextField(
              controller: _floorDetails,
              labelText: localization.house_number,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              onSaved: (value) =>
                  context
                      .read<OrderEntity>()
                      .shippingAddressEntity
                      .floarDetails = value
                      ?.trim(),
            ),
            Gaps.h16,
            AppButton.text(
              label: localization.save_address_for_next_time,
              icon: Icons.bookmark_add_outlined,
              onPressed: _saveCurrentAddress,
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
