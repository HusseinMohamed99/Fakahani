import 'dart:math';

import 'package:fakahani/features/home/data/model/cart_item_model.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

/// Shared family cart (Stage 5): one cart document the whole
/// family adds to through a short share code / link text.
///
/// Guards (mirrored in firestore.rules): only the owner
/// creates/deletes the cart; members (owner + joined uids)
/// read and update items; joining is adding your own uid to
/// `memberIds` and nothing else. The code is the document id,
/// so knowing the code is what lets a signed-in family member
/// find and join it — share it like a house key.
class SharedCart {
  const SharedCart({
    required this.code,
    required this.ownerId,
    required this.ownerName,
    required this.memberIds,
    required this.items,
    required this.updatedAt,
  });

  factory SharedCart.fromJson(String code, Map<String, dynamic> json) {
    return SharedCart(
      code: code,
      ownerId: json['ownerId']?.toString() ?? '',
      ownerName: json['ownerName']?.toString() ?? '',
      memberIds: (json['memberIds'] as List? ?? const <Object?>[])
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList(),
      items: (json['items'] as List? ?? const <Object?>[])
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (e) =>
                CartItemModel.fromJson(Map<String, dynamic>.from(e)).toEntity(),
          )
          .toList(),
      updatedAt:
          DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  /// Share code = Firestore document id (e.g. `FAK-7K2P9Q`).
  final String code;
  final String ownerId;
  final String ownerName;
  final List<String> memberIds;
  final List<CartItemEntity> items;
  final DateTime updatedAt;

  bool isOwner(String userId) => userId.isNotEmpty && userId == ownerId;
  bool isMember(String userId) => isOwner(userId) || memberIds.contains(userId);

  double get subtotal => CartEntity(List.of(items)).subtotal;
  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  /// Text the owner sends the family (WhatsApp etc.). The
  /// code inside is what the join field accepts, with or
  /// without the surrounding text/link.
  String shareText({required bool isArabic}) => isArabic
      ? 'تعالى نعمل سلة فاكهاني مع بعض 🍓 افتح التطبيق، '
            'السلة، سلة العيلة، ودخل الكود: $code'
      : 'Let\'s build a Fakahani cart together 🍓 Open the app, '
            'Cart, Family cart, and enter the code: $code';

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'ownerId': ownerId,
    'ownerName': ownerName,
    'memberIds': memberIds,
    'items': items
        .map((item) => CartItemModel.fromEntity(item).toJson())
        .toList(),
    'updatedAt': DateTime.now().toIso8601String(),
  };

  SharedCart copyWith({List<String>? memberIds, List<CartItemEntity>? items}) {
    return SharedCart(
      code: code,
      ownerId: ownerId,
      ownerName: ownerName,
      memberIds: memberIds ?? this.memberIds,
      items: items ?? this.items,
      updatedAt: DateTime.now(),
    );
  }
}

/// Share-code alphabet without look-alike characters.
const String sharedCartCodeAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

/// Generates a code like `FAK-7K2P9Q`. [random] is injectable
/// for tests; production uses a secure source.
String generateSharedCartCode([Random? random]) {
  final rng = random ?? Random.secure();
  final body = List.generate(
    6,
    (_) => sharedCartCodeAlphabet[rng.nextInt(sharedCartCodeAlphabet.length)],
  ).join();
  return 'FAK-$body';
}

/// Extracts a share code from whatever the user pasted: the
/// bare code, the share text, or a link containing it.
/// Returns null when no valid code is present.
String? parseSharedCartCode(String input) {
  final match = RegExp(
    r'FAK-?[A-HJ-KM-NP-Z2-9]{6}',
    caseSensitive: false,
  ).firstMatch(input.trim().toUpperCase());
  if (match == null) return null;
  final raw = match.group(0)!.replaceAll('-', '');
  return 'FAK-${raw.substring(3)}';
}

/// Merges [incoming] lines into [current] (same line identity
/// as the personal cart), respecting known stock caps.
/// Returns the merged list; inputs are not mutated.
List<CartItemEntity> mergeSharedCartItems({
  required List<CartItemEntity> current,
  required List<CartItemEntity> incoming,
}) {
  final cart = CartEntity(
    current.map((item) => item.copyWithQuantity(item.quantity)).toList(),
  );
  for (final item in incoming) {
    cart.addCartItem(item.copyWithQuantity(item.quantity));
  }
  return cart.cartItems;
}
