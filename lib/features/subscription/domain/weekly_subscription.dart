/// Weekly fruit subscription (اشتراك فاكهة أسبوعي).
///
/// Pure logic, no Flutter/Firebase: the store persists it
/// per-user in Firestore with a local fallback, and the UI
/// renders it. Payment is cash on delivery only.
///
/// The discount percent is a stored, admin-set value
/// (`settings/subscription.discountPercent` in Firestore).
/// Its honest default is 0 — the app never invents a
/// subscription discount the owner did not set.
enum SubscriptionStatus { active, paused, cancelled }

class SubscriptionItem {
  const SubscriptionItem({
    required this.productCode,
    required this.quantity,
    this.nameAr,
    this.nameEn,
    this.name,
  });

  factory SubscriptionItem.fromJson(Map<String, dynamic> json) {
    return SubscriptionItem(
      productCode: json['productCode']?.toString() ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      nameAr: json['nameAr']?.toString(),
      nameEn: json['nameEn']?.toString(),
      name: json['name']?.toString(),
    );
  }

  final String productCode;
  final int quantity;
  final String? nameAr;
  final String? nameEn;
  final String? name;

  String nameFor({required bool isArabic}) {
    final preferred = isArabic ? nameAr : nameEn;
    final fallback = isArabic ? nameEn : nameAr;
    for (final value in [preferred, fallback, name]) {
      if (value != null && value.trim().isNotEmpty) return value;
    }
    return productCode;
  }

  Map<String, dynamic> toJson() => {
    'productCode': productCode,
    'quantity': quantity,
    if (nameAr != null) 'nameAr': nameAr,
    if (nameEn != null) 'nameEn': nameEn,
    if (name != null) 'name': name,
  };
}

class WeeklySubscription {
  const WeeklySubscription({
    required this.items,
    required this.weekday,
    required this.slotStartHour,
    required this.slotEndHour,
    this.status = SubscriptionStatus.active,
    this.discountPercent = 0,
    this.reminderEnabled = true,
    this.basketId,
    this.createdAt,
    this.updatedAt,
  });

  factory WeeklySubscription.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = <SubscriptionItem>[];
    if (rawItems is List) {
      for (final raw in rawItems) {
        if (raw is Map) {
          final item = SubscriptionItem.fromJson(
            Map<String, dynamic>.from(raw),
          );
          if (item.productCode.trim().isNotEmpty && item.quantity > 0) {
            items.add(item);
          }
        }
      }
    }
    return WeeklySubscription(
      items: items,
      weekday: _clampWeekday((json['weekday'] as num?)?.toInt() ?? 6),
      slotStartHour: (json['slotStartHour'] as num?)?.toInt() ?? 9,
      slotEndHour: (json['slotEndHour'] as num?)?.toInt() ?? 12,
      status: SubscriptionStatus.values.firstWhere(
        (s) => s.name == json['status']?.toString(),
        orElse: () => SubscriptionStatus.active,
      ),
      discountPercent: _clampPercent(
        (json['discountPercent'] as num?)?.toDouble() ?? 0,
      ),
      reminderEnabled: json['reminderEnabled'] != false,
      basketId: json['basketId']?.toString(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
    );
  }

  final List<SubscriptionItem> items;

  /// Dart weekday: 1 = Monday … 7 = Sunday.
  final int weekday;
  final int slotStartHour;
  final int slotEndHour;
  final SubscriptionStatus status;

  /// Stored admin-set discount percent (0 = none set).
  final double discountPercent;
  final bool reminderEnabled;

  /// Source weekly-basket id when picked from a basket.
  final String? basketId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isActive => status == SubscriptionStatus.active;
  bool get isUsable =>
      items.isNotEmpty && status != SubscriptionStatus.cancelled;

  String get slotLabel => '$slotStartHour:00 – $slotEndHour:00';

  WeeklySubscription copyWith({
    List<SubscriptionItem>? items,
    int? weekday,
    int? slotStartHour,
    int? slotEndHour,
    SubscriptionStatus? status,
    double? discountPercent,
    bool? reminderEnabled,
    String? basketId,
    DateTime? updatedAt,
  }) {
    return WeeklySubscription(
      items: items ?? this.items,
      weekday: weekday ?? this.weekday,
      slotStartHour: slotStartHour ?? this.slotStartHour,
      slotEndHour: slotEndHour ?? this.slotEndHour,
      status: status ?? this.status,
      discountPercent: discountPercent ?? this.discountPercent,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      basketId: basketId ?? this.basketId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Next delivery date (date only) strictly after [now]'s
  /// slot start: if today is the weekday and the slot has not
  /// started yet, delivery is today, otherwise the coming
  /// occurrence. Null when paused/cancelled.
  DateTime? nextDeliveryDate(DateTime now) {
    if (!isActive) return null;
    var date = DateTime(now.year, now.month, now.day);
    var add = (weekday - date.weekday) % 7;
    if (add == 0 && now.hour >= slotStartHour) add = 7;
    date = date.add(Duration(days: add));
    return date;
  }

  /// Smart reminder moment: 18:00 on the day before the next
  /// delivery, so the customer can adjust before the weekly
  /// fruit runs out. Null when not active, reminder off, or
  /// the moment already passed (caller then schedules the
  /// following week's reminder via [nextReminderDate]).
  DateTime? reminderDate(DateTime now) {
    if (!reminderEnabled) return null;
    final delivery = nextDeliveryDate(now);
    if (delivery == null) return null;
    final reminder = DateTime(
      delivery.year,
      delivery.month,
      delivery.day - 1,
      18,
    );
    return reminder.isAfter(now) ? reminder : null;
  }

  /// The next future reminder, rolling a week forward when
  /// this week's reminder moment already passed.
  DateTime? nextReminderDate(DateTime now) {
    final first = reminderDate(now);
    if (first != null) return first;
    if (!reminderEnabled || !isActive) return null;
    final delivery = nextDeliveryDate(now);
    if (delivery == null) return null;
    return DateTime(delivery.year, delivery.month, delivery.day + 6, 18);
  }

  /// Money math on a real items subtotal: the stored discount
  /// percent is applied exactly as stored (0 = no discount).
  ({double subtotal, double discount, double total}) totalsFor(
    double itemsSubtotal,
  ) {
    final subtotal = itemsSubtotal < 0 ? 0.0 : itemsSubtotal;
    final discount = _round2(subtotal * discountPercent / 100);
    return (
      subtotal: _round2(subtotal),
      discount: discount,
      total: _round2(subtotal - discount),
    );
  }

  Map<String, dynamic> toJson() => {
    'items': items.map((i) => i.toJson()).toList(),
    'weekday': weekday,
    'slotStartHour': slotStartHour,
    'slotEndHour': slotEndHour,
    'status': status.name,
    'discountPercent': discountPercent,
    'reminderEnabled': reminderEnabled,
    if (basketId != null) 'basketId': basketId,
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    'paymentMethod': 'cash_on_delivery',
  };
}

int _clampWeekday(int value) => value < 1 ? 1 : (value > 7 ? 7 : value);

double _clampPercent(double value) =>
    value.isNaN || value < 0 ? 0 : (value > 100 ? 100 : value);

double _round2(double value) => double.parse(value.toStringAsFixed(2));

/// Parses the admin-set subscription discount from the
/// `settings/subscription` document. Anything missing or
/// invalid is honestly 0.
double parseSubscriptionDiscountPercent(Object? raw) {
  if (raw is Map) {
    return _clampPercent((raw['discountPercent'] as num?)?.toDouble() ?? 0);
  }
  return 0;
}

/// Reminder moment when there is no subscription: 18:00 six
/// days after the last order, i.e. just before a weekly
/// shopper's fruit runs out. Null when already past.
DateTime? reminderFromLastOrder({
  required DateTime? lastOrderAt,
  required DateTime now,
}) {
  if (lastOrderAt == null) return null;
  final reminder = DateTime(
    lastOrderAt.year,
    lastOrderAt.month,
    lastOrderAt.day + 6,
    18,
  );
  return reminder.isAfter(now) ? reminder : null;
}
