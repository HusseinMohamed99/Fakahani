import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';

/// Pure dashboard math (Stage 5) over the real orders and
/// products the admin already loads. Cancelled orders never
/// count as sales. Nothing is estimated or invented: an
/// empty store produces honest zeros and empty lists.

/// Sales + order count for one calendar window.
class SalesWindow {
  const SalesWindow({required this.sales, required this.orders});

  final double sales;
  final int orders;

  double get averageOrder => orders == 0 ? 0 : sales / orders;
}

/// One day of the sales chart.
class DaySales {
  const DaySales({
    required this.day,
    required this.sales,
    required this.orders,
  });

  final DateTime day;
  final double sales;
  final int orders;
}

/// A product's real sold quantity/revenue across orders.
class TopProduct {
  const TopProduct({
    required this.name,
    required this.nameAr,
    required this.nameEn,
    required this.quantity,
    required this.revenue,
  });

  final String name;
  final String? nameAr;
  final String? nameEn;
  final int quantity;
  final double revenue;

  String nameFor({required bool isArabic}) {
    final primary = isArabic ? nameAr : nameEn;
    if (primary != null && primary.isNotEmpty) return primary;
    final fallback = isArabic ? nameEn : nameAr;
    return (fallback == null || fallback.isEmpty) ? name : fallback;
  }
}

/// One customer aggregated from their real orders (and the
/// user document when admin could read it).
class AdminCustomer {
  const AdminCustomer({
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.ordersCount,
    required this.totalSpent,
    required this.lastOrderAt,
    required this.loyaltyPoints,
  });

  final String userId;
  final String name;
  final String email;
  final String phone;
  final int ordersCount;
  final double totalSpent;
  final DateTime? lastOrderAt;
  final int loyaltyPoints;
}

class DashboardStats {
  const DashboardStats({
    required this.today,
    required this.week,
    required this.month,
    required this.allTime,
    required this.lastSevenDays,
    required this.topProducts,
    required this.lowStock,
    required this.outOfStockCount,
    required this.pendingOrders,
    required this.activeOrders,
  });

  final SalesWindow today;

  /// Rolling last 7 days including today.
  final SalesWindow week;

  /// Rolling last 30 days including today.
  final SalesWindow month;
  final SalesWindow allTime;

  /// Oldest → today, always exactly 7 entries (chart input).
  final List<DaySales> lastSevenDays;
  final List<TopProduct> topProducts;

  /// Known stock at or below [lowStockThreshold], lowest
  /// first. Unknown stock is never listed as low.
  final List<ProductEntity> lowStock;
  final int outOfStockCount;

  /// Orders still in `received` (need attention first).
  final int pendingOrders;

  /// Orders received/preparing/on-the-way.
  final int activeOrders;

  bool get hasSales => allTime.orders > 0;

  static const int lowStockThreshold = 5;

  static DashboardStats compute({
    required List<OrderPreviewEntity> orders,
    required List<ProductEntity> products,
    required DateTime now,
    int topLimit = 5,
  }) {
    final todayStart = DateTime(now.year, now.month, now.day);
    final weekStart = todayStart.subtract(const Duration(days: 6));
    final monthStart = todayStart.subtract(const Duration(days: 29));

    SalesWindow window(DateTime? from) {
      var sales = 0.0;
      var count = 0;
      for (final order in orders) {
        if (order.orderStatus == OrderStatus.cancelled) continue;
        if (from != null && order.date.isBefore(from)) continue;
        sales += order.totalPrice;
        count++;
      }
      return SalesWindow(sales: sales, orders: count);
    }

    final days = <DaySales>[
      for (var i = 6; i >= 0; i--)
        () {
          final day = todayStart.subtract(Duration(days: i));
          final next = day.add(const Duration(days: 1));
          var sales = 0.0;
          var count = 0;
          for (final order in orders) {
            if (order.orderStatus == OrderStatus.cancelled) continue;
            if (order.date.isBefore(day) || !order.date.isBefore(next)) {
              continue;
            }
            sales += order.totalPrice;
            count++;
          }
          return DaySales(day: day, sales: sales, orders: count);
        }(),
    ];

    final byProduct = <String, TopProduct>{};
    for (final order in orders) {
      if (order.orderStatus == OrderStatus.cancelled) continue;
      for (final item in order.orderProducts) {
        final key = item.code.isNotEmpty ? item.code : item.name;
        final existing = byProduct[key];
        byProduct[key] = TopProduct(
          name: item.name,
          nameAr: item.nameAr,
          nameEn: item.nameEn,
          quantity: (existing?.quantity ?? 0) + item.quantity,
          revenue: (existing?.revenue ?? 0) + item.price * item.quantity,
        );
      }
    }
    final top = byProduct.values.toList()
      ..sort((a, b) {
        final byQty = b.quantity.compareTo(a.quantity);
        return byQty != 0 ? byQty : b.revenue.compareTo(a.revenue);
      });

    final low =
        products
            .where(
              (p) =>
                  p.isActive &&
                  p.stock != null &&
                  p.stock! <= lowStockThreshold,
            )
            .toList()
          ..sort((a, b) => (a.stock ?? 0).compareTo(b.stock ?? 0));

    return DashboardStats(
      today: window(todayStart),
      week: window(weekStart),
      month: window(monthStart),
      allTime: window(null),
      lastSevenDays: days,
      topProducts: top.take(topLimit).toList(),
      lowStock: low,
      outOfStockCount: products
          .where((p) => p.isActive && p.stock != null && p.stock! <= 0)
          .length,
      pendingOrders: orders
          .where((o) => o.orderStatus == OrderStatus.received)
          .length,
      activeOrders: orders.where((o) => !o.orderStatus.isTerminal).length,
    );
  }
}

/// Aggregates customers from orders, enriched with user
/// documents ([usersById] raw maps) when available. Orders
/// without a user id still surface under their address name
/// so no real customer is silently dropped.
List<AdminCustomer> aggregateCustomers({
  required List<OrderPreviewEntity> orders,
  Map<String, Map<String, dynamic>> usersById =
      const <String, Map<String, dynamic>>{},
}) {
  final grouped = <String, List<OrderPreviewEntity>>{};
  for (final order in orders) {
    final key = order.userId.isNotEmpty
        ? order.userId
        : 'guest:${order.shippingAddress?.phone ?? order.orderId}';
    grouped.putIfAbsent(key, () => <OrderPreviewEntity>[]).add(order);
  }

  final customers = <AdminCustomer>[];
  grouped.forEach((key, customerOrders) {
    final user = usersById[key];
    final sorted = [...customerOrders]
      ..sort((a, b) => b.date.compareTo(a.date));
    final latest = sorted.first;
    final spent = customerOrders
        .where((o) => o.orderStatus != OrderStatus.cancelled)
        .fold<double>(0, (sum, o) => sum + o.totalPrice);
    String text(Object? value) => value?.toString().trim() ?? '';
    customers.add(
      AdminCustomer(
        userId: key,
        name: text(user?['name']).isNotEmpty
            ? text(user?['name'])
            : (latest.shippingAddress?.name?.trim() ?? ''),
        email: text(user?['email']),
        phone: text(user?['phone']).isNotEmpty
            ? text(user?['phone'])
            : (latest.shippingAddress?.phone?.trim() ?? ''),
        ordersCount: customerOrders.length,
        totalSpent: spent,
        lastOrderAt: latest.date,
        loyaltyPoints: (user?['loyaltyPoints'] as num?)?.toInt() ?? 0,
      ),
    );
  });
  customers.sort((a, b) => b.totalSpent.compareTo(a.totalSpent));
  return customers;
}

/// Admin orders filter + search (Stage 5): status, free-text
/// over order id / customer name / phone / product names,
/// and an optional "needs courier" cut. Pure and testable;
/// the UI drives it from one summary row + bottom sheet.
class AdminOrderFilter {
  const AdminOrderFilter({
    this.status,
    this.query = '',
    this.needsCourierOnly = false,
    this.todayOnly = false,
  });

  final OrderStatus? status;
  final String query;
  final bool needsCourierOnly;
  final bool todayOnly;

  bool get isActive =>
      status != null ||
      query.trim().isNotEmpty ||
      needsCourierOnly ||
      todayOnly;

  List<OrderPreviewEntity> apply(
    List<OrderPreviewEntity> orders, {
    required DateTime now,
  }) {
    final needle = query.trim().toLowerCase();
    final todayStart = DateTime(now.year, now.month, now.day);
    return orders.where((order) {
      if (status != null && order.orderStatus != status) return false;
      if (todayOnly && order.date.isBefore(todayStart)) return false;
      if (needsCourierOnly &&
          (order.orderStatus.isTerminal || order.courier.isAssigned)) {
        return false;
      }
      if (needle.isEmpty) return true;
      final haystack = <String>[
        order.orderId,
        order.shippingAddress?.name ?? '',
        order.shippingAddress?.phone ?? '',
        order.courier.name ?? '',
        for (final item in order.orderProducts) ...<String>[
          item.name,
          item.nameAr ?? '',
          item.nameEn ?? '',
          item.code,
        ],
      ].join(' ').toLowerCase();
      return haystack.contains(needle);
    }).toList();
  }
}
