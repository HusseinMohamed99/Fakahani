/// Lifecycle of an order, parsed from the free-form `status`
/// string stored on the Firestore order document.
///
/// Orders placed before Phase 4 carry `status: 'pending'`; that
/// (and any unrecognized value) reads as [received] so old orders
/// keep working without a data migration. New writes use
/// [firestoreValue].
enum OrderStatus {
  received,
  preparing,
  onTheWay,
  delivered,
  cancelled;

  /// Value written back to Firestore for this status.
  String get firestoreValue => name;

  /// Position on the tracking timeline, or -1 for [cancelled]
  /// (which is shown as a terminal banner, not a timeline step).
  int get stepIndex => switch (this) {
        OrderStatus.received => 0,
        OrderStatus.preparing => 1,
        OrderStatus.onTheWay => 2,
        OrderStatus.delivered => 3,
        OrderStatus.cancelled => -1,
      };

  bool get isTerminal =>
      this == OrderStatus.delivered || this == OrderStatus.cancelled;

  /// The customer may cancel only before preparation starts.
  bool get canCancel => this == OrderStatus.received;

  /// Delivery slot / address note may be edited only before
  /// preparation starts, same window as cancelling.
  bool get canEdit => this == OrderStatus.received;

  /// Legal forward transitions. Cancellation is only reachable
  /// from [received]; terminal states go nowhere.
  bool canTransitionTo(OrderStatus next) => switch (this) {
        OrderStatus.received =>
          next == OrderStatus.preparing || next == OrderStatus.cancelled,
        OrderStatus.preparing => next == OrderStatus.onTheWay,
        OrderStatus.onTheWay => next == OrderStatus.delivered,
        OrderStatus.delivered || OrderStatus.cancelled => false,
      };

  /// The steps shown on the tracking timeline, in order.
  static const List<OrderStatus> timelineSteps = [
    OrderStatus.received,
    OrderStatus.preparing,
    OrderStatus.onTheWay,
    OrderStatus.delivered,
  ];

  /// Tolerant parser for the stored status string: case,
  /// underscores, hyphens and spaces are ignored, and the legacy
  /// values already in Firestore (`pending`, `shipped`, ...)
  /// map onto the lifecycle. Unknown/empty reads as [received].
  static OrderStatus parse(String? raw) {
    final normalized =
        (raw ?? '').toLowerCase().replaceAll(RegExp(r'[\s_\-]'), '');
    return switch (normalized) {
      'preparing' || 'inpreparation' || 'inprogress' || 'processing' =>
        OrderStatus.preparing,
      'ontheway' ||
      'outfordelivery' ||
      'shipped' ||
      'shipping' ||
      'delivering' =>
        OrderStatus.onTheWay,
      'delivered' || 'completed' || 'complete' || 'done' =>
        OrderStatus.delivered,
      'cancelled' || 'canceled' || 'cancel' => OrderStatus.cancelled,
      // 'pending', 'new', 'received', 'accepted', 'confirmed'
      // and anything unrecognized.
      _ => OrderStatus.received,
    };
  }
}
