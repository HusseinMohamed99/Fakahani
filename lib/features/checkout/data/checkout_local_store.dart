import 'dart:convert';

import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_slot.dart';
import 'package:fakahani/features/checkout/domain/entities/saved_address.dart';

/// Minimal string key-value surface the checkout stores need.
/// The production implementation is [CachingHelper]
/// (SharedPreferences); tests inject an in-memory fake, so the
/// CRUD/selection logic is verified without platform channels.
abstract class CheckoutKeyValueStore {
  String read(String key);
  Future<bool> write(String key, String value);
  Future<void> remove(String key);
}

class CachingHelperKeyValueStore implements CheckoutKeyValueStore {
  const CachingHelperKeyValueStore();

  @override
  String read(String key) => CachingHelper.getString(key);

  @override
  Future<bool> write(String key, String value) =>
      CachingHelper.setData(key, value);

  @override
  Future<void> remove(String key) => CachingHelper.removeData(key);
}

/// Saved addresses + selected address, persisted locally as a
/// JSON list (offline fallback). CheckoutSyncStore mirrors
/// them to the user document for cross-device use.
class SavedAddressesStore {
  SavedAddressesStore([CheckoutKeyValueStore? store])
      : _store = store ?? const CachingHelperKeyValueStore();

  final CheckoutKeyValueStore _store;

  List<SavedAddress> load() {
    final raw = _store.read(SharedPrefKeys.savedAddresses);
    if (raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(SavedAddress.fromJson)
          .where((address) => address.id.isNotEmpty)
          .toList();
    } catch (_) {
      // Corrupt local data must never crash checkout; the user
      // can simply add the address again.
      return const [];
    }
  }

  String? get selectedId {
    final value = _store.read(SharedPrefKeys.selectedAddressId).trim();
    return value.isEmpty ? null : value;
  }

  SavedAddress? get selected {
    final id = selectedId;
    if (id == null) return null;
    for (final address in load()) {
      if (address.id == id) return address;
    }
    return null;
  }

  Future<List<SavedAddress>> add(SavedAddress address) async {
    final addresses = [...load(), address];
    await _persist(addresses);
    return addresses;
  }

  Future<List<SavedAddress>> update(SavedAddress address) async {
    final addresses = load()
        .map((item) => item.id == address.id ? address : item)
        .toList();
    await _persist(addresses);
    return addresses;
  }

  Future<List<SavedAddress>> delete(String id) async {
    final addresses = load().where((item) => item.id != id).toList();
    await _persist(addresses);
    if (selectedId == id) {
      await _store.remove(SharedPrefKeys.selectedAddressId);
    }
    return addresses;
  }

  Future<void> select(String? id) async {
    if (id == null || id.isEmpty) {
      await _store.remove(SharedPrefKeys.selectedAddressId);
    } else {
      await _store.write(SharedPrefKeys.selectedAddressId, id);
    }
  }

  /// Replaces the local copy wholesale (remote merge result)
  /// and the selection, keeping local storage the offline
  /// fallback that mirrors the synced prefs.
  Future<void> replaceAll(
    List<SavedAddress> addresses,
    String? selectedId,
  ) async {
    await _persist(addresses);
    await select(selectedId);
  }

  Future<void> _persist(List<SavedAddress> addresses) {
    return _store.write(
      SharedPrefKeys.savedAddresses,
      jsonEncode(addresses.map((address) => address.toJson()).toList()),
    );
  }
}

/// Last chosen delivery slot, persisted locally and restored
/// (when still bookable) on the next checkout.
class DeliverySlotStore {
  DeliverySlotStore([CheckoutKeyValueStore? store])
      : _store = store ?? const CachingHelperKeyValueStore();

  final CheckoutKeyValueStore _store;

  DeliverySlot restore({DateTime? now}) {
    return DeliverySlots.resolveSelection(
      _store.read(SharedPrefKeys.deliverySlotId),
      now ?? DateTime.now(),
    );
  }

  Future<void> save(DeliverySlot slot) {
    return _store.write(SharedPrefKeys.deliverySlotId, slot.id);
  }

  String? get savedId {
    final value = _store.read(SharedPrefKeys.deliverySlotId).trim();
    return value.isEmpty ? null : value;
  }

  Future<void> saveId(String? id) async {
    if (id == null || id.isEmpty) {
      await _store.remove(SharedPrefKeys.deliverySlotId);
    } else {
      await _store.write(SharedPrefKeys.deliverySlotId, id);
    }
  }
}
