import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/checkout/data/checkout_sync_store.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:fakahani/core/widgets/app_text_field.dart';
import 'package:fakahani/core/widgets/custom_secondary_app_bar.dart';
import 'package:fakahani/features/checkout/data/checkout_local_store.dart';
import 'package:fakahani/features/checkout/domain/entities/saved_address.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

/// Saved delivery addresses (local persistence only).
///
/// In manage mode (from profile/settings) tapping an address
/// makes it the default. In picker mode (from checkout) tapping
/// returns it to the caller, which fills the order's shipping
/// address. Add/edit/delete work in both modes.
class SavedAddressesView extends StatefulWidget {
  const SavedAddressesView({super.key, this.picker = false, this.store});

  final bool picker;

  /// Injectable for tests; defaults to CachingHelper storage.
  final SavedAddressesStore? store;

  @override
  State<SavedAddressesView> createState() => _SavedAddressesViewState();
}

class _SavedAddressesViewState extends State<SavedAddressesView> {
  late final SavedAddressesStore _store =
      widget.store ?? SavedAddressesStore();
  late List<SavedAddress> _addresses = _store.load();
  String? _selectedId;

  CheckoutSyncStore? get _sync => getIt.isRegistered<DatabaseServices>()
      ? CheckoutSyncStore(getIt<DatabaseServices>())
      : null;

  @override
  void initState() {
    super.initState();
    _selectedId = _store.selectedId;
    _pullRemote();
  }

  /// Cross-device sync: merge the user-document copy into
  /// local storage (remote wins when present; local is pushed
  /// up on first sync). Best-effort, local stays fallback.
  Future<void> _pullRemote() async {
    final sync = _sync;
    if (sync == null || widget.store != null) return;
    final remote = await sync.pull();
    final local = CheckoutPrefs(
      addresses: _store.load(),
      selectedAddressId: _store.selectedId,
    );
    final merged = mergeCheckoutPrefs(local: local, remote: remote);
    await _store.replaceAll(
      merged.addresses,
      merged.selectedAddressId,
    );
    if (remote.isEmpty && !local.isEmpty) {
      await sync.push(merged);
    }
    if (mounted) _refresh();
  }

  void _pushRemote() {
    final sync = _sync;
    if (sync == null || widget.store != null) return;
    sync.push(
      CheckoutPrefs(
        addresses: _store.load(),
        selectedAddressId: _store.selectedId,
        deliverySlotId: DeliverySlotStore().savedId,
      ),
    );
  }

  void _refresh() {
    setState(() {
      _addresses = _store.load();
      _selectedId = _store.selectedId;
    });
  }

  Future<void> _onTapAddress(SavedAddress address) async {
    await _store.select(address.id);
    _pushRemote();
    if (!mounted) return;
    if (widget.picker) {
      Navigator.of(context).pop(address);
    } else {
      _refresh();
    }
  }

  Future<void> _addOrEdit([SavedAddress? existing]) async {
    final result = await Navigator.of(context).push<SavedAddress>(
      MaterialPageRoute(
        builder: (_) => SavedAddressFormView(existing: existing),
      ),
    );
    if (result == null || !mounted) return;
    if (existing == null) {
      await _store.add(result);
      await _store.select(result.id);
    } else {
      await _store.update(result);
    }
    _pushRemote();
    if (mounted) _refresh();
  }

  Future<void> _delete(SavedAddress address) async {
    final localization = context.localization;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localization.delete_address),
        content: Text(localization.delete_address_confirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localization.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(localization.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _store.delete(address.id);
    _pushRemote();
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    return Scaffold(
      appBar: customSecondaryAppBar(
        context,
        title: localization.saved_addresses,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          child: Column(
            children: [
              Expanded(
                child: _addresses.isEmpty
                    ? AppStateView.empty(
                        icon: Icons.location_on_outlined,
                        title: localization.saved_addresses,
                        message: localization.no_saved_addresses,
                        actionLabel: localization.add_address,
                        onAction: () => _addOrEdit(),
                      )
                    : ListView.separated(
                        itemCount: _addresses.length,
                        separatorBuilder: (_, __) => Gaps.h12,
                        itemBuilder: (context, index) {
                          final address = _addresses[index];
                          final isSelected = address.id == _selectedId;
                          return Material(
                            color: colors.surface,
                            borderRadius:
                                BorderRadius.circular(AppRadius.lg),
                            child: InkWell(
                              onTap: () => _onTapAddress(address),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.lg),
                              child: Container(
                                padding:
                                    const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.lg),
                                  border: Border.all(
                                    color: isSelected
                                        ? colors.primary
                                        : colors.border,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      isSelected
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_unchecked,
                                      color: colors.primary,
                                    ),
                                    Gaps.w12,
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            address.name,
                                            style: context
                                                .textStyles.titleMedium,
                                          ),
                                          Gaps.h4,
                                          Text(
                                            address.summary,
                                            style: context
                                                .textStyles.bodyMedium
                                                .copyWith(
                                              color:
                                                  colors.onSurfaceVariant,
                                            ),
                                          ),
                                          Text(
                                            address.phone,
                                            style: context
                                                .textStyles.bodyMedium
                                                .copyWith(
                                              color:
                                                  colors.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                      ),
                                      tooltip: localization.edit,
                                      onPressed: () =>
                                          _addOrEdit(address),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                      ),
                                      tooltip: localization.delete,
                                      onPressed: () => _delete(address),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              if (_addresses.isNotEmpty) ...[
                Gaps.h16,
                AppButton.primary(
                  label: localization.add_address,
                  icon: Icons.add_location_alt_outlined,
                  onPressed: () => _addOrEdit(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Add/edit form. Name, phone, address and city are required;
/// email/floor/details are optional and map onto the existing
/// ShippingAddressEntity fields.
class SavedAddressFormView extends StatefulWidget {
  const SavedAddressFormView({super.key, this.existing});

  final SavedAddress? existing;

  @override
  State<SavedAddressFormView> createState() => _SavedAddressFormViewState();
}

class _SavedAddressFormViewState extends State<SavedAddressFormView> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _phone = TextEditingController(text: widget.existing?.phone);
  late final _address =
      TextEditingController(text: widget.existing?.address);
  late final _city = TextEditingController(text: widget.existing?.city);
  late final _email = TextEditingController(text: widget.existing?.email);
  late final _floor = TextEditingController(text: widget.existing?.floor);
  late final _floorDetails =
      TextEditingController(text: widget.existing?.floorDetails);

  @override
  void dispose() {
    for (final controller in [
      _name,
      _phone,
      _address,
      _city,
      _email,
      _floor,
      _floorDetails,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final address = SavedAddress(
      id: widget.existing?.id ?? const Uuid().v4(),
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      city: _city.text.trim(),
      email: _email.text.trim(),
      floor: _floor.text.trim(),
      floorDetails: _floorDetails.text.trim(),
    );
    if (!address.isValid) {
      context.showSnackBar(context.localization.required_field);
      return;
    }
    Navigator.of(context).pop(address);
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    String? required(String? value) =>
        (value == null || value.trim().isEmpty)
            ? localization.required_field
            : null;
    return Scaffold(
      appBar: customSecondaryAppBar(
        context,
        title: widget.existing == null
            ? localization.add_address
            : localization.edit_address,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
            children: [
              AppTextField(
                controller: _name,
                labelText: localization.full_name,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                validator: required,
              ),
              Gaps.h12,
              AppTextField(
                controller: _phone,
                labelText: localization.phone_number,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: required,
              ),
              Gaps.h12,
              AppTextField(
                controller: _address,
                labelText: localization.address,
                keyboardType: TextInputType.streetAddress,
                textInputAction: TextInputAction.next,
                validator: required,
              ),
              Gaps.h12,
              AppTextField(
                controller: _city,
                labelText: localization.city,
                textInputAction: TextInputAction.next,
                validator: required,
              ),
              Gaps.h12,
              AppTextField(
                controller: _email,
                labelText: localization.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              Gaps.h12,
              AppTextField(
                controller: _floor,
                labelText: localization.floor_number,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
              ),
              Gaps.h12,
              AppTextField(
                controller: _floorDetails,
                labelText: localization.house_number,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
              ),
              Gaps.h24,
              AppButton.primary(
                label: localization.save_address,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
