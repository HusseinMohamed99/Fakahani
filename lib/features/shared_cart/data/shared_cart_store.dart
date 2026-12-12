import 'package:fakahani/core/helpers/constants/firebase_endpoints.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/shared_cart/domain/shared_cart.dart';

/// Firestore access for the shared family cart
/// (`sharedCarts/{code}`). Rules enforce owner/member
/// guards; this store also checks membership client-side so
/// the UI can explain instead of failing silently.
class SharedCartStore {
  SharedCartStore(this._db);

  final DatabaseServices _db;

  static const String _lastCodeKey = 'shared_cart_last_code';

  String? get lastCode {
    try {
      if (!CachingHelper.isInitialized) return null;
      final value = CachingHelper.getData(_lastCodeKey)?.toString() ?? '';
      return value.isEmpty ? null : value;
    } catch (_) {
      return null;
    }
  }

  Future<void> _remember(String? code) async {
    try {
      if (!CachingHelper.isInitialized) return;
      await CachingHelper.setData(_lastCodeKey, code ?? '');
    } catch (_) {
      // Remembering is a convenience only.
    }
  }

  /// Creates a new shared cart owned by [ownerId], seeded
  /// with [initialItems] (usually the current personal cart).
  /// Retries on the rare code collision.
  Future<SharedCart> create({
    required String ownerId,
    required String ownerName,
    required List<CartItemEntity> initialItems,
  }) async {
    for (var attempt = 0; attempt < 5; attempt++) {
      final code = generateSharedCartCode();
      final exists = await _db.checkIfDocumentExists(
        path: FirebaseEndpoints.sharedCarts,
        documentID: code,
      );
      if (exists) continue;
      final cart = SharedCart(
        code: code,
        ownerId: ownerId,
        ownerName: ownerName,
        memberIds: <String>[ownerId],
        items: List.of(initialItems),
        updatedAt: DateTime.now(),
      );
      await _db.addData(
        path: FirebaseEndpoints.sharedCarts,
        documentID: code,
        data: cart.toJson(),
      );
      await _remember(code);
      return cart;
    }
    throw StateError('Could not allocate a shared cart code');
  }

  /// Loads a cart by code; null when it does not exist (or
  /// rules hide it from a non-member who has not joined —
  /// joining first is the documented flow).
  Future<SharedCart?> load(String code) async {
    final dynamic data = await _db.getData(
      path: FirebaseEndpoints.sharedCarts,
      documentID: code,
    );
    if (data is! Map) return null;
    return SharedCart.fromJson(code, Map<String, dynamic>.from(data));
  }

  /// Joins [code] as [userId]: adds only the caller's own uid
  /// to memberIds (the one update rules allow a non-member).
  /// Returns the joined cart, or null when the code is wrong.
  Future<SharedCart?> join({
    required String code,
    required String userId,
  }) async {
    // Read first: rules allow a signed-in user who knows the
    // code to read the cart to join it; items stay guarded
    // for writes until membership lands.
    final cart = await load(code);
    if (cart == null) return null;
    if (cart.isMember(userId)) {
      await _remember(code);
      return cart;
    }
    final members = <String>[...cart.memberIds, userId];
    await _db.updateData(
      path: FirebaseEndpoints.sharedCarts,
      documentID: code,
      data: <String, dynamic>{
        'memberIds': members,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
    await _remember(code);
    return cart.copyWith(memberIds: members);
  }

  /// Live cart updates for members (items/members change).
  Stream<SharedCart?> watch(String code) {
    return _db
        .watchWhere(
          path: FirebaseEndpoints.sharedCarts,
          field: 'code',
          isEqualTo: code,
        )
        .map((docs) {
          if (docs.isEmpty) return null;
          return SharedCart.fromJson(code, docs.first);
        });
  }

  /// Replaces the shared items (member write).
  Future<SharedCart> saveItems(
    SharedCart cart,
    List<CartItemEntity> items,
  ) async {
    final updated = cart.copyWith(items: List.of(items));
    await _db.updateData(
      path: FirebaseEndpoints.sharedCarts,
      documentID: cart.code,
      data: <String, dynamic>{
        'items': updated.toJson()['items'],
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
    return updated;
  }

  /// Leaves the cart (member removes only themselves).
  Future<void> leave({required SharedCart cart, required String userId}) async {
    if (cart.isOwner(userId)) {
      throw StateError('Owner deletes the cart instead of leaving');
    }
    await _db.updateData(
      path: FirebaseEndpoints.sharedCarts,
      documentID: cart.code,
      data: <String, dynamic>{
        'memberIds': cart.memberIds.where((id) => id != userId).toList(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
    await _remember(null);
  }

  /// Deletes the cart (owner only, enforced by rules too).
  Future<void> delete(SharedCart cart) async {
    await _db.deleteData(
      path: FirebaseEndpoints.sharedCarts,
      documentID: cart.code,
    );
    await _remember(null);
  }
}
