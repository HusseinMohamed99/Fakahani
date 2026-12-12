/// Courier assignment for live order tracking (Stage 5).
///
/// There is no maps package (not approved by name), so live
/// tracking is an honest in-app timeline driven by these
/// admin-updated fields: who the courier is, how to call
/// them, where they are in the delivery leg, and the ETA the
/// admin promised. Nothing is simulated — an unassigned order
/// says exactly that.
enum CourierStatus {
  unassigned,
  assigned,
  pickedUp,
  nearby,
  arrived;

  String get firestoreValue => name;

  /// Tolerant parser for the stored string.
  static CourierStatus parse(String? raw) {
    final normalized = (raw ?? '').toLowerCase().replaceAll(
      RegExp(r'[\s_\-]'),
      '',
    );
    return switch (normalized) {
      'assigned' => CourierStatus.assigned,
      'pickedup' || 'collected' => CourierStatus.pickedUp,
      'nearby' || 'near' || 'arriving' => CourierStatus.nearby,
      'arrived' || 'atdoor' => CourierStatus.arrived,
      _ => CourierStatus.unassigned,
    };
  }

  String labelFor({required bool isArabic}) => switch (this) {
    CourierStatus.unassigned =>
      isArabic ? 'لسه ما اتعيّنش مندوب' : 'No courier assigned yet',
    CourierStatus.assigned =>
      isArabic ? 'اتعيّن مندوب لطلبك' : 'Courier assigned to your order',
    CourierStatus.pickedUp =>
      isArabic ? 'المندوب استلم الطلب' : 'Courier picked up your order',
    CourierStatus.nearby => isArabic ? 'المندوب قرب يوصل' : 'Courier is nearby',
    CourierStatus.arrived => isArabic ? 'المندوب وصل' : 'Courier has arrived',
  };
}

/// The courier fields stored on an order document. All
/// additive/optional; absent on orders placed before Stage 5.
class CourierInfo {
  const CourierInfo({
    this.name,
    this.phone,
    this.status = CourierStatus.unassigned,
    this.etaAt,
  });

  factory CourierInfo.fromJson(Map<String, dynamic> json) {
    String? text(String key) {
      final value = json[key]?.toString().trim() ?? '';
      return value.isEmpty ? null : value;
    }

    return CourierInfo(
      name: text('courierName'),
      phone: text('courierPhone'),
      status: CourierStatus.parse(json['courierStatus']?.toString()),
      etaAt: DateTime.tryParse(json['courierEtaAt']?.toString() ?? ''),
    );
  }

  final String? name;
  final String? phone;
  final CourierStatus status;

  /// Promised arrival time set by admin; null = not promised.
  final DateTime? etaAt;

  bool get isAssigned =>
      status != CourierStatus.unassigned &&
      ((name?.trim().isNotEmpty ?? false) ||
          (phone?.trim().isNotEmpty ?? false));

  /// Whole minutes until [etaAt] from [now]; null when no ETA
  /// was promised, negative when it already passed.
  int? minutesUntilEta(DateTime now) => etaAt?.difference(now).inMinutes;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'courierName': name?.trim() ?? '',
    'courierPhone': phone?.trim() ?? '',
    'courierStatus': status.firestoreValue,
    'courierEtaAt': etaAt?.toIso8601String(),
    'courierUpdatedAt': DateTime.now().toIso8601String(),
  };
}
