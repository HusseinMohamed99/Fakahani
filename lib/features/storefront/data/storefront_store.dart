import 'package:fakahani/core/entities/promo_banner.dart';
import 'package:fakahani/core/helpers/constants/firebase_endpoints.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/checkout/domain/entities/delivery_zone.dart';

/// Customer-facing reads for the Stage 4 admin-controlled
/// storefront data: promo banners, delivery zones and the
/// gift-wrapping fee. Every read is best-effort — offline,
/// rules-denied or not-yet-published rules return the honest
/// fallback (no banners, no zones, fee 0), never an error
/// screen and never invented data.
///
/// Banner/zone queries filter `isActive == true` in Firestore
/// itself: the security rules only allow public reads of
/// active documents, and rules are not filters, so an
/// unfiltered collection read would be denied as soon as one
/// inactive document exists.
class StorefrontStore {
  StorefrontStore(this._db);

  final DatabaseServices _db;

  Future<List<PromoBanner>> loadBanners() async {
    try {
      final data = await _db.getData(
        path: FirebaseEndpoints.banners,
        query: <String, dynamic>{'field': 'isActive', 'isEqualTo': true},
      );
      if (data is! List) return const <PromoBanner>[];
      return sortedBanners(
        data
            .whereType<Map<dynamic, dynamic>>()
            .map((doc) => PromoBanner.fromJson(Map<String, dynamic>.from(doc)))
            .where((banner) => banner.id.isNotEmpty)
            .toList(),
      );
    } catch (_) {
      return const <PromoBanner>[];
    }
  }

  Future<List<DeliveryZone>> loadZones() async {
    try {
      final data = await _db.getData(
        path: FirebaseEndpoints.deliveryZones,
        query: <String, dynamic>{'field': 'isActive', 'isEqualTo': true},
      );
      if (data is! List) return const <DeliveryZone>[];
      return activeZones(
        data
            .whereType<Map<dynamic, dynamic>>()
            .map((doc) => DeliveryZone.fromJson(Map<String, dynamic>.from(doc)))
            .where((zone) => zone.id.isNotEmpty)
            .toList(),
      );
    } catch (_) {
      return const <DeliveryZone>[];
    }
  }

  /// Admin-set gift-wrapping fee from `settings/store`
  /// (`giftWrappingFee`, EGP). Honest default 0 when unset,
  /// negative, or unreachable — wrapping is then free and
  /// the UI says so.
  /// Admin-set minimum order from `settings/store`
  /// (`minOrderEgp`, EGP). 0 = no minimum. Remote Config
  /// `min_order_egp` takes precedence when the owner sets it
  /// in the console; this is the in-app admin control.
  Future<double> loadMinOrderEgp() async {
    try {
      final data = await _db.getData(
        path: FirebaseEndpoints.settings,
        documentID: 'store',
      );
      return parseMinOrderEgp(data);
    } catch (_) {
      return 0;
    }
  }

  Future<double> loadGiftWrappingFee() async {
    try {
      final data = await _db.getData(
        path: FirebaseEndpoints.settings,
        documentID: 'store',
      );
      return parseGiftWrappingFee(data);
    } catch (_) {
      return 0;
    }
  }
}

/// Parses `settings/store.giftWrappingFee`; anything missing
/// or invalid means 0 (free wrapping), never a guessed fee.
double parseGiftWrappingFee(Object? data) {
  if (data is! Map) return 0;
  final raw = data['giftWrappingFee'];
  final value = raw is num
      ? raw.toDouble()
      : double.tryParse(raw?.toString().trim() ?? '');
  if (value == null || value.isNaN || value < 0) return 0;
  return value;
}

/// Parses `settings/store.minOrderEgp`; missing/invalid = 0.
double parseMinOrderEgp(Object? data) {
  if (data is! Map) return 0;
  final raw = data['minOrderEgp'];
  final value = raw is num
      ? raw.toDouble()
      : double.tryParse(raw?.toString().trim() ?? '');
  if (value == null || value.isNaN || value < 0) return 0;
  return value;
}

/// Effective minimum: Remote Config wins when set (> 0),
/// otherwise the admin in-app setting applies.
double effectiveMinOrderEgp({
  required double remoteConfigValue,
  required double storeValue,
}) => remoteConfigValue > 0 ? remoteConfigValue : storeValue;
