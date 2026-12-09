import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';

/// One in-app notification, derived from a real order's current
/// status. There is no notifications collection and no offers
/// feed in the backend today, so nothing here is invented: each
/// order contributes exactly one notification for the status it
/// is currently in, and it becomes a new (unread) notification
/// when that status changes because [id] embeds the status.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.order,
    required this.status,
    required this.date,
    required this.isRead,
  });

  final String id;
  final OrderPreviewEntity order;
  final OrderStatus status;

  /// When the status last changed, when the order carries it;
  /// otherwise the order date.
  final DateTime date;
  final bool isRead;

  String get orderId => order.orderId;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      order: order,
      status: status,
      date: date,
      isRead: isRead ?? this.isRead,
    );
  }

  static String idFor(String orderId, OrderStatus status) =>
      'order_${orderId}_${status.name}';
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

  static int unreadCount(List<AppNotification> items) =>
      items.where((item) => !item.isRead).length;
}
