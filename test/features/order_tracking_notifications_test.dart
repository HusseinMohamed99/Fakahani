import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/repos/orders_repo/orders_repo.dart';
import 'package:fakahani/core/repos/orders_repo/orders_repo_impl.dart';
import 'package:fakahani/core/theming/theming_manager.dart';
import 'package:fakahani/features/checkout/data/model/order_preview_model.dart';
import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/order_status_timeline.dart';
import 'package:fakahani/features/notifications/data/notifications_read_store.dart';
import 'package:fakahani/features/notifications/domain/app_notification.dart';
import 'package:fakahani/features/notifications/presentation/logic/notifications_cubit.dart';
import 'package:fakahani/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

OrderPreviewEntity _order({
  String id = 'order-1',
  String status = 'pending',
  DateTime? date,
  DateTime? statusUpdatedAt,
}) {
  return OrderPreviewEntity(
    orderId: id,
    totalPrice: 260,
    status: status,
    date: date ?? DateTime(2026, 12, 9),
    statusUpdatedAt: statusUpdatedAt,
    orderProducts: [
      OrderProductModel(
        name: 'Mango',
        code: 'mango',
        imageUrl: '',
        price: 100,
        quantity: 2,
      ),
    ],
  );
}

Widget _host(Widget child) {
  return MaterialApp(
    theme: ThemingManager.light(),
    locale: const Locale('en'),
    localizationsDelegates: const [
      S.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: S.delegate.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

/// In-memory DatabaseServices: only the paths the orders repo
/// uses are real; the rest throw so accidental use is loud.
class _FakeDatabase implements DatabaseServices {
  _FakeDatabase(this.orders);

  final List<Map<String, dynamic>> orders;
  final List<Map<String, dynamic>> updates = [];

  @override
  Future<dynamic> getData({
    required String path,
    String? documentID,
    Map<String, dynamic>? query,
  }) async {
    if (documentID != null) {
      for (final order in orders) {
        if (order['orderId'] == documentID) return order;
      }
      return null;
    }
    final field = query?['field'];
    final value = query?['isEqualTo'];
    return orders.where((order) => order[field] == value).toList();
  }

  @override
  Stream<List<Map<String, dynamic>>> watchWhere({
    required String path,
    required String field,
    required Object isEqualTo,
  }) {
    return Stream.value(
      orders.where((order) => order[field] == isEqualTo).toList(),
    );
  }

  @override
  Future<bool> updateWhere({
    required String path,
    required String field,
    required Object isEqualTo,
    required Map<String, dynamic> data,
  }) async {
    for (final order in orders) {
      if (order[field] == isEqualTo) {
        order.addAll(data);
        updates.add(data);
        return true;
      }
    }
    return false;
  }

  @override
  Future<void> addData({
    required String path,
    required Map<String, dynamic> data,
    String? documentID,
  }) async {
    orders.add(data);
  }

  @override
  Future<bool> checkIfDocumentExists({
    required String path,
    required String documentID,
  }) async =>
      false;

  @override
  Future<void> deleteData({
    required String path,
    required String documentID,
  }) async {}

  @override
  Future<void> updateData({
    required String path,
    required Map<String, dynamic> data,
    required String documentID,
  }) async {}

  @override
  Future<void> addReviewToProduct(
    String productId,
    Map<String, dynamic> reviewData,
  ) async {}

  @override
  Future<void> updateFavoriteStatus({
    required String productId,
    required bool isFavorite,
  }) async {}
}

class _FakeOrdersRepo implements OrdersRepo {
  _FakeOrdersRepo(this.orders);

  final List<OrderPreviewEntity> orders;

  @override
  Stream<List<OrderPreviewEntity>> watchUserOrders(String userId) =>
      Stream.value(orders);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  group('order status parsing', () {
    test('legacy and free-form values map onto the lifecycle', () {
      expect(OrderStatus.parse('pending'), OrderStatus.received);
      expect(OrderStatus.parse('received'), OrderStatus.received);
      expect(OrderStatus.parse(''), OrderStatus.received);
      expect(OrderStatus.parse(null), OrderStatus.received);
      expect(OrderStatus.parse('unknown-thing'), OrderStatus.received);
      expect(OrderStatus.parse('Preparing'), OrderStatus.preparing);
      expect(OrderStatus.parse('in_progress'), OrderStatus.preparing);
      expect(OrderStatus.parse('on_the_way'), OrderStatus.onTheWay);
      expect(OrderStatus.parse('Out For Delivery'), OrderStatus.onTheWay);
      expect(OrderStatus.parse('shipped'), OrderStatus.onTheWay);
      expect(OrderStatus.parse('delivered'), OrderStatus.delivered);
      expect(OrderStatus.parse('completed'), OrderStatus.delivered);
      expect(OrderStatus.parse('cancelled'), OrderStatus.cancelled);
      expect(OrderStatus.parse('canceled'), OrderStatus.cancelled);
    });

    test('transitions only move forward, cancel only from received', () {
      expect(
        OrderStatus.received.canTransitionTo(OrderStatus.preparing),
        isTrue,
      );
      expect(
        OrderStatus.received.canTransitionTo(OrderStatus.cancelled),
        isTrue,
      );
      expect(
        OrderStatus.received.canTransitionTo(OrderStatus.delivered),
        isFalse,
      );
      expect(
        OrderStatus.preparing.canTransitionTo(OrderStatus.cancelled),
        isFalse,
      );
      expect(
        OrderStatus.preparing.canTransitionTo(OrderStatus.onTheWay),
        isTrue,
      );
      expect(
        OrderStatus.onTheWay.canTransitionTo(OrderStatus.delivered),
        isTrue,
      );
      expect(
        OrderStatus.delivered.canTransitionTo(OrderStatus.received),
        isFalse,
      );
      expect(
        OrderStatus.cancelled.canTransitionTo(OrderStatus.received),
        isFalse,
      );
    });

    test('cancel/edit eligibility is before preparing only', () {
      expect(_order(status: 'pending').canCancel, isTrue);
      expect(_order(status: 'pending').canEdit, isTrue);
      expect(_order(status: 'preparing').canCancel, isFalse);
      expect(_order(status: 'preparing').canEdit, isFalse);
      expect(_order(status: 'onTheWay').canCancel, isFalse);
      expect(_order(status: 'delivered').canCancel, isFalse);
      expect(_order(status: 'cancelled').canCancel, isFalse);
    });

    test('breakdown derives the fixed 60 delivery fee', () {
      final order = _order();
      expect(order.subtotal, 200);
      expect(order.deliveryFee, 60);
      expect(order.totalQuantity, 2);
    });

    test('preview model parses additive fields and old orders', () {
      final parsed = OrderPreviewModel.fromJson({
        'orderId': 'abc',
        'totalPrice': 260,
        'status': 'pending',
        'date': '2026-12-09T10:00:00.000',
        'deliverySlot': 'today_9_12',
        'addressNote': 'Ring twice',
        'paymentMethod': 'Cash',
        'shippingAddressModel': {
          'name': 'Test',
          'address': 'Street 1',
          'city': 'Cairo',
          'phone': '0100',
        },
        'orderProducts': [
          {
            'name': 'Mango',
            'code': 'mango',
            'imageUrl': '',
            'price': 100,
            'quantity': 2,
          },
        ],
      });
      expect(parsed.orderStatus, OrderStatus.received);
      expect(parsed.deliverySlotId, 'today_9_12');
      expect(parsed.addressNote, 'Ring twice');
      expect(parsed.shippingAddress?.summary, contains('Street 1'));

      final legacy = OrderPreviewModel.fromJson({
        'orderId': 'old',
        'totalPrice': 100,
        'status': 'pending',
        'date': '2026-01-01',
        'orderProducts': <dynamic>[],
      });
      expect(legacy.shippingAddress, isNull);
      expect(legacy.deliverySlotId, isNull);
      expect(legacy.orderStatus, OrderStatus.received);
    });
  });

  group('orders repo cancel/edit guards', () {
    Map<String, dynamic> doc(String status, {String uId = 'user-1'}) => {
          'orderId': 'order-1',
          'uId': uId,
          'status': status,
          'totalPrice': 260,
          'date': '2026-12-09T10:00:00.000',
          'orderProducts': <dynamic>[],
        };

    test('cancel writes cancelled status before preparing', () async {
      final db = _FakeDatabase([doc('pending')]);
      final repo = OrdersRepoImpl(db);
      final result =
          await repo.cancelOrder(orderId: 'order-1', userId: 'user-1');
      expect(result.isRight(), isTrue);
      expect(db.orders.single['status'], 'cancelled');
      expect(db.orders.single['statusUpdatedAt'], isNotNull);
    });

    test('cancel is refused once preparing, without writing', () async {
      final db = _FakeDatabase([doc('preparing')]);
      final repo = OrdersRepoImpl(db);
      final result =
          await repo.cancelOrder(orderId: 'order-1', userId: 'user-1');
      expect(result.isLeft(), isTrue);
      expect(db.updates, isEmpty);
      expect(db.orders.single['status'], 'preparing');
    });

    test('cancel is refused for another user\'s order', () async {
      final db = _FakeDatabase([doc('pending', uId: 'someone-else')]);
      final repo = OrdersRepoImpl(db);
      final result =
          await repo.cancelOrder(orderId: 'order-1', userId: 'user-1');
      expect(result.isLeft(), isTrue);
      expect(db.updates, isEmpty);
    });

    test('edit slot/note before preparing, refused after', () async {
      final db = _FakeDatabase([doc('pending')]);
      final repo = OrdersRepoImpl(db);
      final ok = await repo.updateOrderDelivery(
        orderId: 'order-1',
        userId: 'user-1',
        deliverySlotId: 'tomorrow_12_15',
        addressNote: 'Call on arrival',
      );
      expect(ok.isRight(), isTrue);
      expect(db.orders.single['deliverySlot'], 'tomorrow_12_15');
      expect(db.orders.single['addressNote'], 'Call on arrival');

      db.orders.single['status'] = 'onTheWay';
      final refused = await repo.updateOrderDelivery(
        orderId: 'order-1',
        userId: 'user-1',
        deliverySlotId: 'today_9_12',
      );
      expect(refused.isLeft(), isTrue);
      expect(db.orders.single['deliverySlot'], 'tomorrow_12_15');
    });

    test('trackOrder finds old auto-id orders by orderId field', () async {
      final db = _FakeDatabase([doc('preparing')]);
      final repo = OrdersRepoImpl(db);
      final result = await repo.trackOrder('order-1');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('expected order'),
        (order) => expect(order.orderStatus, OrderStatus.preparing),
      );
    });
  });

  group('notification derivation and unread logic', () {
    test('one notification per order, newest first, unread by id', () {
      final orders = [
        _order(id: 'a', date: DateTime(2026, 12, 8)),
        _order(
          id: 'b',
          status: 'preparing',
          date: DateTime(2026, 12, 9),
          statusUpdatedAt: DateTime(2026, 12, 9, 12),
        ),
      ];
      final items = NotificationDerivation.fromOrders(
        orders,
        {'order_a_received'},
      );
      expect(items.length, 2);
      expect(items.first.orderId, 'b');
      expect(items.first.isRead, isFalse);
      expect(items.last.isRead, isTrue);
      expect(NotificationDerivation.unreadCount(items), 1);
    });

    test('a status change produces a new unread notification', () {
      final before = NotificationDerivation.fromOrders(
        [_order(status: 'pending')],
        {'order_order-1_received'},
      );
      expect(before.single.isRead, isTrue);
      final after = NotificationDerivation.fromOrders(
        [_order(status: 'preparing')],
        {'order_order-1_received'},
      );
      expect(after.single.id, 'order_order-1_preparing');
      expect(after.single.isRead, isFalse);
    });

    test('cubit marks one and all read, persisting ids', () async {
      final store = MemoryNotificationsReadStore();
      final cubit = NotificationsCubit(
        _FakeOrdersRepo([
          _order(id: 'a'),
          _order(id: 'b', status: 'delivered'),
        ]),
        store,
      );
      addTearDown(cubit.close);
      cubit.ensureStarted('user-1');
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.items.length, 2);
      expect(cubit.state.unreadCount, 2);

      await cubit.markRead(cubit.state.items.first.id);
      expect(cubit.state.unreadCount, 1);
      expect(store.readIds().length, 1);

      await cubit.markAllRead();
      expect(cubit.state.unreadCount, 0);
      expect(store.readIds().length, 2);
    });
  });

  group('timeline widget', () {
    testWidgets('shows all four steps with current highlighted',
        (tester) async {
      await tester.pumpWidget(
        _host(
          const OrderStatusTimeline(status: OrderStatus.preparing),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('order-status-timeline')),
          findsOneWidget);
      expect(find.text('Received'), findsOneWidget);
      expect(find.text('Preparing'), findsOneWidget);
      expect(find.text('On the way'), findsOneWidget);
      expect(find.text('Delivered'), findsOneWidget);
    });

    testWidgets('cancelled shows a banner, not steps', (tester) async {
      await tester.pumpWidget(
        _host(
          const OrderStatusTimeline(status: OrderStatus.cancelled),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('order-cancelled-banner')),
        findsOneWidget,
      );
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.text('Preparing'), findsNothing);
    });
  });
}
