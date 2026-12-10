import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/checkout/domain/entities/saved_address.dart';

/// Checkout preferences as stored on the user document
/// (`users/{uid}`): saved addresses, the selected address id
/// and the preferred delivery-slot id. Local storage stays
/// the offline fallback; this is the cross-device copy.
class CheckoutPrefs {
  const CheckoutPrefs({
    this.addresses = const [],
    this.selectedAddressId,
    this.deliverySlotId,
  });

  final List<SavedAddress> addresses;
  final String? selectedAddressId;
  final String? deliverySlotId;

  bool get isEmpty =>
      addresses.isEmpty &&
      selectedAddressId == null &&
      deliverySlotId == null;

  SavedAddress? get selectedAddress {
    for (final address in addresses) {
      if (address.id == selectedAddressId) return address;
    }
    return addresses.isEmpty ? null : addresses.first;
  }
}

/// Pure merge rule, unit-tested without Firebase: a non-empty
/// remote address list wins (it is the cross-device truth);
/// otherwise local addresses are kept (and pushed up on first
/// sync). The selected id must exist in the chosen list, and
/// the remote slot preference wins when present.
CheckoutPrefs mergeCheckoutPrefs({
  required CheckoutPrefs local,
  required CheckoutPrefs remote,
}) {
  final addresses =
      remote.addresses.isNotEmpty ? remote.addresses : local.addresses;
  String? selectedId = remote.addresses.isNotEmpty
      ? remote.selectedAddressId
      : local.selectedAddressId;
  if (selectedId != null &&
      !addresses.any((address) => address.id == selectedId)) {
    selectedId = addresses.isEmpty ? null : addresses.first.id;
  }
  return CheckoutPrefs(
    addresses: addresses,
    selectedAddressId: selectedId,
    deliverySlotId: remote.deliverySlotId ?? local.deliverySlotId,
  );
}

/// Firestore sync for [CheckoutPrefs]. Every operation is
/// best-effort: signed out, offline or rules-denied simply
/// leaves the local copy in charge, never an error state.
class CheckoutSyncStore {
  CheckoutSyncStore(this._db, {String? Function()? userIdProvider})
      : _userIdProvider = userIdProvider ?? tryGetUserId;

  final DatabaseServices _db;
  final String? Function() _userIdProvider;

  String? get _userId {
    final id = _userIdProvider();
    return id == null || id.isEmpty ? null : id;
  }

  Future<CheckoutPrefs> pull() async {
    final userId = _userId;
    if (userId == null) return const CheckoutPrefs();
    try {
      final data = await _db.getData(path: 'users', documentID: userId);
      if (data is! Map) return const CheckoutPrefs();
      final rawAddresses = data['savedAddresses'];
      final addresses = rawAddresses is List
          ? rawAddresses
                .whereType<Map<dynamic, dynamic>>()
                .map(
                  (e) => SavedAddress.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .where((address) => address.id.isNotEmpty)
                .toList()
          : const <SavedAddress>[];
      return CheckoutPrefs(
        addresses: addresses,
        selectedAddressId: data['selectedAddressId']?.toString(),
        deliverySlotId: data['deliverySlotId']?.toString(),
      );
    } catch (_) {
      return const CheckoutPrefs();
    }
  }

  Future<void> push(CheckoutPrefs prefs) async {
    final userId = _userId;
    if (userId == null) return;
    final data = <String, dynamic>{
      'savedAddresses': prefs.addresses
          .map((address) => address.toJson())
          .toList(),
      'selectedAddressId': prefs.selectedAddressId,
      'deliverySlotId': prefs.deliverySlotId,
      'checkoutPrefsUpdatedAt': DateTime.now().toIso8601String(),
    };
    try {
      await _db.updateData(
        path: 'users',
        documentID: userId,
        data: data,
      );
    } catch (_) {
      // User document may not exist yet (fresh social sign-in
      // race): create it with only the prefs fields. An
      // existing document is never overwritten wholesale.
      try {
        final existing = await _db.getData(
          path: 'users',
          documentID: userId,
        );
        if (existing == null) {
          await _db.addData(
            path: 'users',
            documentID: userId,
            data: data,
          );
        }
      } catch (_) {
        // Local copy remains the fallback.
      }
    }
  }
}
