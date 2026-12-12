import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';

enum AppNotificationKind { orderStatus, stockBack }

/// One in-app notification. Order notifications are derived
/// from a real order's current status (each order contributes
/// exactly one, and it becomes new/unread when the status
/// changes because [id] embeds the status). Back-in-stock
/// notifications (Stage 4) are created when a stock alert
/// fires and persisted under `users/{uid}/notifications`
/// plus an on-device copy; they carry the product instead of
/// an order. Nothing here is invented.
class AppNotification {
  const AppNotification({
    required this.id,
    this.order,
    this.status,
    required this.date,
    required this.isRead,
    this.kind = AppNotificationKind.orderStatus,
    this.productCode,
    this.productNameAr = '',
    this.productNameEn = '',
    this.productName = '',
  });

  final String id;
  final OrderPreviewEntity? order;
  final OrderStatus? status;

  /// When the status last changed / the stock alert fired.
  final DateTime date;
  final bool isRead;
  final AppNotificationKind kind;

  /// Back-in-stock product snapshot (kind == stockBack).
  final String? productCode;
  final String productNameAr;
  final String productNameEn;
  final String productName;

  String get orderId => order?.orderId ?? '';

  bool get isStockBack => kind == AppNotificationKind.stockBack;

  String productNameFor({required bool isArabic}) {
    final primary = isArabic ? productNameAr : productNameEn;
    if (primary.isNotEmpty) return primary;
    final fallback = isArabic ? productNameEn : productNameAr;
    return fallback.isNotEmpty ? fallback : productName;
  }

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      order: order,
      status: status,
      date: date,
      isRead: isRead ?? this.isRead,
      kind: kind,
      productCode: productCode,
      productNameAr: productNameAr,
      productNameEn: productNameEn,
      productName: productName,
    );
  }

  static String idFor(String orderId, OrderStatus status) =>
      'order_${orderId}_${status.name}';

  /// Parses a persisted stock-back notification document
  /// (`users/{uid}/notifications` or the on-device copy).
  /// Returns null for order entries and malformed documents.
  static AppNotification? stockBackFromJson(
    Map<String, dynamic> json, {
    required Set<String> readIds,
  }) {
    if (json['type']?.toString() != 'stock_back') return null;
    final id = json['id']?.toString().trim() ?? '';
    final code = json['productCode']?.toString().trim() ?? '';
    if (id.isEmpty || code.isEmpty) return null;
    return AppNotification(
      id: id,
      date:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      isRead: readIds.contains(id),
      kind: AppNotificationKind.stockBack,
      productCode: code,
      productNameAr: json['productNameAr']?.toString() ?? '',
      productNameEn: json['productNameEn']?.toString() ?? '',
      productName: json['productName']?.toString() ?? '',
    );
  }

  Map<String, dynamic> stockBackToJson() => <String, dynamic>{
    'id': id,
    'type': 'stock_back',
    'productCode': productCode ?? '',
    'productNameAr': productNameAr,
    'productNameEn': productNameEn,
    'productName': productName,
    'createdAt': date.toIso8601String(),
  };
}

/// Pure derivation + unread logic, kept free of Flutter/Firebase
/// so it is unit-testable.
abstract final class NotificationDerivation {
  /// Builds the notification list for [orders], newest first,
  /// marking the ones whose id is in [readIds] as read.
  static List<AppNotification> fromOrders(
    List<OrderPreviewEntity> orders,
    Set<String> readIds,
  ) {
    final items = [
      for (final order in orders)
        AppNotification(
          id: AppNotification.idFor(order.orderId, order.orderStatus),
          order: order,
          status: order.orderStatus,
          date: order.statusUpdatedAt ?? order.date,
          isRead: readIds.contains(
            AppNotification.idFor(order.orderId, order.orderStatus),
          ),
        ),
    ];
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  /// Order + stock-back notifications merged newest first,
  /// deduplicated by id (the persisted copy wins).
  static List<AppNotification> merge(
    List<AppNotification> orderItems,
    List<AppNotification> stockItems,
  ) {
    final byId = <String, AppNotification>{};
    for (final item in orderItems) {
      byId[item.id] = item;
    }
    for (final item in stockItems) {
      byId[item.id] = item;
    }
    return byId.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  static int unreadCount(List<AppNotification> items) =>
      items.where((item) => !item.isRead).length;
}
