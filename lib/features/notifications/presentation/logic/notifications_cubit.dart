import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/repos/orders_repo/orders_repo.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/notifications/data/notifications_read_store.dart';
import 'package:fakahani/features/notifications/data/stock_alert_store.dart';
import 'package:fakahani/features/notifications/domain/app_notification.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationsState extends Equatable {
  const NotificationsState({
    this.items = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<AppNotification> items;
  final bool isLoading;
  final String? errorMessage;

  int get unreadCount => NotificationDerivation.unreadCount(items);

  NotificationsState copyWith({
    List<AppNotification>? items,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NotificationsState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [items, isLoading, errorMessage];
}

/// Drives the notifications center and the header bell badge
/// from the user's live orders. One shared instance (DI lazy
/// singleton) so the badge and the center never disagree.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(
    this._ordersRepo,
    this._readStore, {
    DatabaseServices? databaseServices,
    StockAlertStore? stockAlertStore,
  }) : _databaseServices = databaseServices,
       _stockAlertStore = stockAlertStore ?? StockAlertStore(databaseServices),
       super(const NotificationsState());

  final OrdersRepo _ordersRepo;
  final NotificationsReadStore _readStore;
  final DatabaseServices? _databaseServices;
  final StockAlertStore _stockAlertStore;

  /// Persisted back-in-stock notifications (Stage 4), merged
  /// with the derived order notifications.
  List<AppNotification> _stockItems = const [];

  /// Notification ids already written to
  /// `users/{uid}/notifications` this session. The document
  /// id embeds order+status, so re-writing is idempotent;
  /// this set just avoids redundant writes. Push *sending*
  /// still needs a trusted server — this is the in-app entry.
  final Set<String> _persistedIds = {};
  StreamSubscription<List<OrderPreviewEntity>>? _subscription;
  String? _userId;
  List<OrderPreviewEntity> _orders = const [];

  /// Starts (or restarts for a different user) the orders
  /// stream. Safe to call repeatedly, e.g. from the bell and
  /// from the notifications route.
  void ensureStarted(String userId) {
    if (userId.isEmpty) return;
    if (_userId == userId) {
      unawaited(refreshStockNotifications());
      return;
    }
    _userId = userId;
    unawaited(refreshStockNotifications());
    emit(state.copyWith(isLoading: true, clearError: true));
    _subscription?.cancel();
    _subscription = _ordersRepo
        .watchUserOrders(userId)
        .listen(
          (orders) {
            _orders = orders;
            _persistEntries(orders);
            if (!isClosed) _emitMerged();
          },
          onError: (Object error) {
            // After logout the orders stream loses permission;
            // that is expected, not a user-facing error.
            if (isClosed) return;
            final text = error.toString();
            if (text.contains('permission-denied') ||
                text.contains('unauthenticated')) {
              emit(const NotificationsState());
              return;
            }
            emit(state.copyWith(isLoading: false, errorMessage: text));
          },
        );
  }

  /// Writes one in-app notification entry per order status
  /// to the owner's subcollection, so the history survives
  /// reinstalls and is deleted with the account. Best-effort:
  /// the derived list above works regardless.
  void _persistEntries(List<OrderPreviewEntity> orders) {
    final db = _databaseServices;
    final userId = _userId;
    if (db == null || userId == null || userId.isEmpty) return;
    for (final order in orders) {
      final id = AppNotification.idFor(order.orderId, order.orderStatus);
      if (!_persistedIds.add(id)) continue;
      db
          .addData(
            path: 'users/$userId/notifications',
            documentID: id,
            data: {
              'orderId': order.orderId,
              'status': order.orderStatus.name,
              'createdAt': (order.statusUpdatedAt ?? order.date)
                  .toIso8601String(),
            },
          )
          .catchError((Object _) {
            _persistedIds.remove(id);
          });
    }
  }

  /// Stops listening (call on logout) and clears state so a
  /// signed-out session never surfaces permission errors.
  void stop() {
    _subscription?.cancel();
    _subscription = null;
    _userId = null;
    _orders = const [];
    _stockItems = const [];
    if (!isClosed) emit(const NotificationsState());
  }

  Future<void> markRead(String notificationId) async {
    final ids = _readStore.readIds()..add(notificationId);
    await _readStore.saveReadIds(ids);
    _rederive(ids);
  }

  Future<void> markAllRead() async {
    final ids = _readStore.readIds()
      ..addAll(state.items.map((item) => item.id));
    await _readStore.saveReadIds(ids);
    _rederive(ids);
  }

  void _rederive(Set<String> readIds) {
    if (isClosed) return;
    _stockItems = _stockItems
        .map((item) => item.copyWith(isRead: readIds.contains(item.id)))
        .toList();
    _emitMerged(readIds: readIds);
  }

  void _emitMerged({Set<String>? readIds}) {
    if (isClosed) return;
    emit(
      NotificationsState(
        items: NotificationDerivation.merge(
          NotificationDerivation.fromOrders(
            _orders,
            readIds ?? _readStore.readIds(),
          ),
          _stockItems,
        ),
      ),
    );
  }

  /// Reloads persisted back-in-stock notifications (account +
  /// on-device) and merges them into the center/badge.
  /// Called on start and after a catalogue stock check fires.
  Future<void> refreshStockNotifications() async {
    try {
      _stockItems = await _stockAlertStore.loadStockNotifications(
        _readStore.readIds(),
      );
    } catch (_) {
      _stockItems = _stockAlertStore.loadLocalStockNotifications(
        _readStore.readIds(),
      );
    }
    _emitMerged();
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
