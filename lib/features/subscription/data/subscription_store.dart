import 'dart:convert';

import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/subscription/domain/weekly_subscription.dart';

/// Weekly-subscription persistence: per-user in Firestore
/// (`users/{uid}.weeklySubscription`) with a local fallback,
/// mirroring the checkout-prefs pattern. Every remote
/// operation is best-effort — signed out, offline or
/// rules-denied leaves the local copy in charge, never an
/// error state.
class SubscriptionStore {
  SubscriptionStore(this._db, {String? Function()? userIdProvider})
    : _userIdProvider = userIdProvider ?? tryGetUserId;

  final DatabaseServices _db;
  final String? Function() _userIdProvider;

  String? get _userId {
    final id = _userIdProvider();
    return id == null || id.isEmpty ? null : id;
  }

  WeeklySubscription? loadLocal() {
    if (!CachingHelper.isInitialized) return null;
    final raw = CachingHelper.getData<dynamic>(
      SharedPrefKeys.weeklySubscription,
    );
    if (raw is! String || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return WeeklySubscription.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Corrupt local copy: treat as none, never crash.
    }
    return null;
  }

  Future<void> saveLocal(WeeklySubscription? subscription) async {
    if (subscription == null) {
      await CachingHelper.removeData(SharedPrefKeys.weeklySubscription);
      return;
    }
    await CachingHelper.setData(
      SharedPrefKeys.weeklySubscription,
      jsonEncode(subscription.toJson()),
    );
  }

  /// Remote copy wins when it is newer (updatedAt); otherwise
  /// the local copy is kept and pushed up. Returns the
  /// effective subscription (may be null).
  Future<WeeklySubscription?> load() async {
    final local = loadLocal();
    final userId = _userId;
    if (userId == null) return local;
    try {
      final data = await _db.getData(path: 'users', documentID: userId);
      if (data is Map && data['weeklySubscription'] is Map) {
        final remote = WeeklySubscription.fromJson(
          Map<String, dynamic>.from(data['weeklySubscription'] as Map),
        );
        final remoteAt = remote.updatedAt;
        final localAt = local?.updatedAt;
        if (local == null ||
            (remoteAt != null &&
                (localAt == null || remoteAt.isAfter(localAt)))) {
          await saveLocal(remote);
          return remote;
        }
      }
    } catch (_) {
      // Offline / rules: local fallback stays in charge.
    }
    return local;
  }

  Future<void> save(WeeklySubscription subscription) async {
    await saveLocal(subscription);
    final userId = _userId;
    if (userId == null) return;
    try {
      await _db.updateData(
        path: 'users',
        documentID: userId,
        data: {'weeklySubscription': subscription.toJson()},
      );
    } catch (_) {
      // Best-effort sync; local copy already saved.
    }
  }

  /// Admin-set discount percent from `settings/subscription`
  /// (public read, admin write in firestore.rules). Honest
  /// default 0 when unset/unreachable.
  Future<double> loadDiscountPercent() async {
    try {
      final data = await _db.getData(
        path: 'settings',
        documentID: 'subscription',
      );
      return parseSubscriptionDiscountPercent(data);
    } catch (_) {
      return 0;
    }
  }

  /// Admin write of the discount percent. Throws on failure
  /// so the admin UI can report it honestly.
  Future<void> saveDiscountPercent(double percent) async {
    await _db.addData(
      path: 'settings',
      documentID: 'subscription',
      data: {
        'discountPercent': percent < 0 ? 0 : (percent > 100 ? 100 : percent),
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
  }
}
