/// A selectable delivery time window (today or tomorrow).
///
/// Pure logic, no Flutter/Firebase: the checkout UI renders these,
/// the local store persists the chosen [id], and the order model
/// carries the id as an additive optional field.
class DeliverySlot {
  const DeliverySlot({
    required this.dayOffset,
    required this.startHour,
    required this.endHour,
  });

  /// 0 = today, 1 = tomorrow.
  final int dayOffset;
  final int startHour;
  final int endHour;

  String get id =>
      '${dayOffset == 0 ? 'today' : 'tomorrow'}_${startHour}_$endHour';

  /// "9:00 – 12:00" style range, 24h so it reads the same in
  /// Arabic and English without extra l10n strings.
  String get rangeLabel => '$startHour:00 – $endHour:00';

  bool get isToday => dayOffset == 0;

  /// A today slot is only bookable while its window has not ended.
  bool isAvailableAt(DateTime now) {
    if (!isToday) return true;
    return now.hour < endHour;
  }

  DateTime dateFor(DateTime now) =>
      DateTime(now.year, now.month, now.day + dayOffset);

  @override
  bool operator ==(Object other) =>
      other is DeliverySlot &&
      other.dayOffset == dayOffset &&
      other.startHour == startHour &&
      other.endHour == endHour;

  @override
  int get hashCode => Object.hash(dayOffset, startHour, endHour);

  @override
  String toString() => 'DeliverySlot($id)';
}

/// The fixed slot catalogue and selection rules.
abstract final class DeliverySlots {
  static const List<(int, int)> _ranges = [
    (9, 12),
    (12, 15),
    (15, 18),
    (18, 21),
  ];

  static const List<DeliverySlot> all = [
    DeliverySlot(dayOffset: 0, startHour: 9, endHour: 12),
    DeliverySlot(dayOffset: 0, startHour: 12, endHour: 15),
    DeliverySlot(dayOffset: 0, startHour: 15, endHour: 18),
    DeliverySlot(dayOffset: 0, startHour: 18, endHour: 21),
    DeliverySlot(dayOffset: 1, startHour: 9, endHour: 12),
    DeliverySlot(dayOffset: 1, startHour: 12, endHour: 15),
    DeliverySlot(dayOffset: 1, startHour: 15, endHour: 18),
    DeliverySlot(dayOffset: 1, startHour: 18, endHour: 21),
  ];

  static List<DeliverySlot> availableAt(DateTime now) =>
      all.where((slot) => slot.isAvailableAt(now)).toList();

  static DeliverySlot? fromId(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final slot in all) {
      if (slot.id == id) return slot;
    }
    return null;
  }

  /// Restores the last selection when it is still bookable,
  /// otherwise falls back to the first available slot. Never
  /// returns null: tomorrow's slots are always available.
  static DeliverySlot resolveSelection(String? savedId, DateTime now) {
    final saved = fromId(savedId);
    if (saved != null && saved.isAvailableAt(now)) return saved;
    return availableAt(now).first;
  }

  // Kept so the range list and [all] cannot silently drift apart
  // in tests.
  static int get rangeCount => _ranges.length;
}
