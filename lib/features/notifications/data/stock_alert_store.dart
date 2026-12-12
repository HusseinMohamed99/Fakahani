import 'dart:convert';

import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/notifications/push_notification_service.dart';
import 'package:fakahani/features/notifications/domain/app_notification.dart';
import 'package:fakahani/features/notifications/domain/stock_alert.dart';

/// Where a stock alert ended up, so the UI can say exactly
/// what happened instead of pretending.
enum StockAlertSaveResult {
  /// Saved to the account (`users/{uid}/stock_alerts`) and
  /// on this device.
  savedToAccount,

  /// Saved on this device only (signed out, offline, or the
  /// account write failed). Still fires on this device.
  savedOnDeviceOnly,
}

/// Back-in-stock alert persistence (Stage 4): per user in
/// Firestore `users/{uid}/stock_alerts/{productCode}` with an
/// on-device copy as the signed-out/offline fallback, mirroring
/// the subscription/checkout-prefs pattern. Remote operations
/// are best-effort; the local copy always works.
class StockAlertStore {
  StockAlertStore(this._db, {String? Function()? userIdProvider})
    : _userIdProvider = userIdProvider ?? tryGetUserId;

  final DatabaseServices? _db;
  final String? Function() _userIdProvider;

  String? get _userId {
    final id = _userIdProvider();
    return id == null || id.isEmpty ? null : id;
  }

  String _path(String userId) => 'users/$userId/stock_alerts';

  List<StockAlert> loadLocal() {
    if (!CachingHelper.isInitialized) return const <StockAlert>[];
    final raw = CachingHelper.getData<dynamic>(SharedPrefKeys.stockAlerts);
    if (raw is! String || raw.isEmpty) return const <StockAlert>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<dynamic, dynamic>>()
            .map((doc) => StockAlert.fromJson(Map<String, dynamic>.from(doc)))
            .where((alert) => alert.productCode.isNotEmpty)
            .toList();
      }
    } catch (_) {
      // Corrupt local copy: treat as none, never crash.
    }
    return const <StockAlert>[];
  }

  Future<void> _saveLocal(List<StockAlert> alerts) async {
    await CachingHelper.setData(
      SharedPrefKeys.stockAlerts,
      jsonEncode(alerts.map((alert) => alert.toJson()).toList()),
    );
  }

  /// Local + account alerts merged by product code (account
  /// copy wins), persisted back locally. Signed out/offline
  /// returns the local list.
  Future<List<StockAlert>> load() async {
    final local = loadLocal();
    final userId = _userId;
    final db = _db;
    if (userId == null || db == null) return local;
    try {
      final data = await db.getData(path: _path(userId), query: {});
      if (data is! List) return local;
      final byCode = <String, StockAlert>{
        for (final alert in local) alert.productCode: alert,
      };
      for (final doc in data.whereType<Map<dynamic, dynamic>>()) {
        final alert = StockAlert.fromJson(Map<String, dynamic>.from(doc));
        if (alert.productCode.isNotEmpty) byCode[alert.productCode] = alert;
      }
      final merged = byCode.values.toList();
      await _saveLocal(merged);
      return merged;
    } catch (_) {
      return local;
    }
  }

  Future<bool> hasAlert(String productCode) async {
    final alerts = await load();
    return alerts.any(
      (alert) => alert.productCode == productCode && alert.notifiedAt == null,
    );
  }

  Future<StockAlertSaveResult> add(ProductEntity product) async {
    final alert = StockAlert.forProduct(product);
    final alerts = [...loadLocal()]
      ..removeWhere((a) => a.productCode == alert.productCode)
      ..add(alert);
    await _saveLocal(alerts);
    final userId = _userId;
    final db = _db;
    if (userId == null || db == null) {
      return StockAlertSaveResult.savedOnDeviceOnly;
    }
    try {
      await db.addData(
        path: _path(userId),
        documentID: alert.productCode,
        data: alert.toJson(),
      );
      return StockAlertSaveResult.savedToAccount;
    } catch (_) {
      return StockAlertSaveResult.savedOnDeviceOnly;
    }
  }

  Future<void> remove(String productCode) async {
    final alerts = [...loadLocal()]
      ..removeWhere((alert) => alert.productCode == productCode);
    await _saveLocal(alerts);
    final userId = _userId;
    final db = _db;
    if (userId == null || db == null) return;
    try {
      await db.deleteData(path: _path(userId), documentID: productCode);
    } catch (_) {
      // Best-effort; the local copy is already gone.
    }
  }

  // --- Persisted stock-back notifications (in-app center) ---

  List<AppNotification> loadLocalStockNotifications(Set<String> readIds) {
    if (!CachingHelper.isInitialized) return const <AppNotification>[];
    final raw = CachingHelper.getData<dynamic>(
      SharedPrefKeys.stockNotifications,
    );
    if (raw is! String || raw.isEmpty) return const <AppNotification>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<dynamic, dynamic>>()
            .map(
              (doc) => AppNotification.stockBackFromJson(
                Map<String, dynamic>.from(doc),
                readIds: readIds,
              ),
            )
            .whereType<AppNotification>()
            .toList();
      }
    } catch (_) {
      // Corrupt local copy: treat as none.
    }
    return const <AppNotification>[];
  }

  Future<void> saveLocalStockNotification(AppNotification notification) async {
    final existing = loadLocalStockNotifications(const <String>{});
    final byId = <String, AppNotification>{
      for (final item in existing) item.id: item,
      notification.id: notification,
    };
    // Bounded: only the most recent stock notifications matter.
    final items = byId.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    await CachingHelper.setData(
      SharedPrefKeys.stockNotifications,
      jsonEncode(items.take(50).map((item) => item.stockBackToJson()).toList()),
    );
  }

  /// Stock-back notifications from the account subcollection
  /// plus the on-device copy, deduplicated by id.
  Future<List<AppNotification>> loadStockNotifications(
    Set<String> readIds,
  ) async {
    final local = loadLocalStockNotifications(readIds);
    final userId = _userId;
    final db = _db;
    if (userId == null || db == null) return local;
    try {
      final data = await db.getData(
        path: 'users/$userId/notifications',
        query: <String, dynamic>{'field': 'type', 'isEqualTo': 'stock_back'},
      );
      if (data is! List) return local;
      final remote = data
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (doc) => AppNotification.stockBackFromJson(
              Map<String, dynamic>.from(doc),
              readIds: readIds,
            ),
          )
          .whereType<AppNotification>()
          .toList();
      return NotificationDerivation.merge(local, remote);
    } catch (_) {
      return local;
    }
  }
}

/// Runs the back-in-stock check against a freshly loaded
/// catalogue: every triggered alert creates an in-app
/// notification (existing notifications center + persisted
/// `users/{uid}/notifications` entry), shows a local
/// notification when the user enabled notifications, and is
/// then removed so it can never fire twice.
class StockAlertService {
  StockAlertService(
    this._store, {
    DatabaseServices? databaseServices,
    String? Function()? userIdProvider,
    Future<void> Function({required String title, required String body})?
    localNotifier,
    bool Function()? notificationsEnabled,
    void Function()? onNotificationsChanged,
  }) : _db = databaseServices,
       _userIdProvider = userIdProvider ?? tryGetUserId,
       _localNotifier =
           localNotifier ?? PushNotificationService.showLocalNotification,
       _notificationsEnabled = notificationsEnabled,
       _onNotificationsChanged = onNotificationsChanged;

  final StockAlertStore _store;
  final DatabaseServices? _db;
  final String? Function() _userIdProvider;
  final Future<void> Function({required String title, required String body})
  _localNotifier;
  final bool Function()? _notificationsEnabled;
  final void Function()? _onNotificationsChanged;

  bool get _pushEnabled {
    final check = _notificationsEnabled;
    if (check != null) return check();
    // Default: the same opt-in flag the push service uses.
    return CachingHelper.isInitialized &&
        CachingHelper.getData<dynamic>(
              SharedPrefKeys.pushNotificationsEnabled,
            ) ==
            true;
  }

  /// Returns the notifications created (empty when nothing
  /// came back). Never throws: a failed check must not break
  /// browsing, and a failed alert removal is retried on the
  /// next catalogue load without duplicating the notification
  /// (its id is deterministic per alert).
  Future<List<AppNotification>> checkCatalog(
    List<ProductEntity> catalog, {
    DateTime? now,
  }) async {
    try {
      final alerts = await _store.load();
      if (alerts.isEmpty) return const <AppNotification>[];
      final triggers = triggeredStockAlerts(alerts: alerts, catalog: catalog);
      if (triggers.isEmpty) return const <AppNotification>[];
      final created = <AppNotification>[];
      for (final trigger in triggers) {
        final product = trigger.product;
        final notification = AppNotification(
          id: trigger.alert.notificationId,
          date: now ?? DateTime.now(),
          isRead: false,
          kind: AppNotificationKind.stockBack,
          productCode: product.code,
          productNameAr: product.nameAr ?? trigger.alert.productNameAr,
          productNameEn: product.nameEn ?? trigger.alert.productNameEn,
          productName: product.name,
        );
        await _store.saveLocalStockNotification(notification);
        await _persistRemote(notification);
        if (_pushEnabled) {
          final name = notification.productNameFor(isArabic: true);
          await _localNotifier(
            title: 'رجع متوفر في فاكهاني',
            body: name.isEmpty
                ? 'منتج كنت مستنيه رجع متوفر'
                : '$name رجع متوفر، اطلبه دلوقتي',
          );
        }
        // Mark notified by removing the alert everywhere.
        await _store.remove(trigger.alert.productCode);
        created.add(notification);
      }
      if (created.isNotEmpty) _onNotificationsChanged?.call();
      return created;
    } catch (_) {
      return const <AppNotification>[];
    }
  }

  Future<void> _persistRemote(AppNotification notification) async {
    final userId = _userIdProvider();
    final db = _db;
    if (userId == null || userId.isEmpty || db == null) return;
    try {
      await db.addData(
        path: 'users/$userId/notifications',
        documentID: notification.id,
        data: notification.stockBackToJson(),
      );
    } catch (_) {
      // On-device copy already saved; center still shows it.
    }
  }
}
