import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/product_options.dart';
import 'package:fakahani/core/logic/product_extras/product_extras.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

/// Weekly basket (سلة الأسبوع). Predefined baskets come from
/// the Firestore `baskets` collection when present; otherwise
/// a fallback basket is composed from the real best-selling /
/// featured catalogue at the sum of real prices — never an
/// invented discount.

class BasketItemSpec {
  const BasketItemSpec({
    required this.productCode,
    this.quantity = 1,
  });

  final String productCode;
  final int quantity;
}

class WeeklyBasket {
  const WeeklyBasket({
    required this.id,
    required this.items,
    this.nameAr,
    this.nameEn,
    this.name,
    this.price,
    this.isFallback = false,
  });

  /// Parses a Firestore basket document. Expected fields:
  /// `nameAr`/`nameEn` (or `name`), `items` (list of
  /// `{productCode|code, quantity|qty}`), optional `price`.
  factory WeeklyBasket.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = <BasketItemSpec>[];
    if (rawItems is List) {
      for (final raw in rawItems) {
        if (raw is! Map) continue;
        final code = parseOptionalString(
          raw['productCode'] ?? raw['code'],
        );
        if (code == null) continue;
        final quantity =
            (raw['quantity'] as num?)?.toInt() ??
            (raw['qty'] as num?)?.toInt() ??
            1;
        if (quantity <= 0) continue;
        items.add(
          BasketItemSpec(productCode: code, quantity: quantity),
        );
      }
    }
    return WeeklyBasket(
      id: parseOptionalString(json['id']) ?? '',
      nameAr: parseOptionalString(json['nameAr']),
      nameEn: parseOptionalString(json['nameEn']),
      name: parseOptionalString(json['name']),
      items: items,
      price: parseOptionalNum(json['price']),
    );
  }

  final String id;
  final String? nameAr;
  final String? nameEn;
  final String? name;
  final List<BasketItemSpec> items;

  /// Stored basket price when the backend sends one. Cart
  /// lines are always priced at the real product prices, so
  /// the UI shows both numbers when they differ instead of
  /// silently charging a different total.
  final double? price;

  /// True when composed locally from the catalogue because
  /// the `baskets` collection had nothing usable.
  final bool isFallback;

  String? nameFor({required bool isArabic}) => localizedOptional(
        isArabic: isArabic,
        arabic: nameAr,
        english: nameEn,
        shared: name,
      );
}

/// A basket resolved against the live catalogue.
class ResolvedBasket {
  const ResolvedBasket({
    required this.basket,
    required this.lines,
    required this.missingCodes,
  });

  final WeeklyBasket basket;

  /// (product, quantity) lines that exist in the catalogue.
  final List<({ProductEntity product, int quantity})> lines;

  /// Item codes with no matching product; reported, never
  /// silently dropped.
  final List<String> missingCodes;

  bool get isEmpty => lines.isEmpty;

  int get totalQuantity =>
      lines.fold(0, (sum, line) => sum + line.quantity);

  /// Sum of the real (effective) product prices.
  double get itemsTotal => lines.fold(
        0,
        (sum, line) =>
            sum + effectivePrice(line.product) * line.quantity,
      );
}

/// Matches basket item codes to catalogue products.
ResolvedBasket resolveBasket(
  WeeklyBasket basket,
  List<ProductEntity> products,
) {
  final byCode = {for (final p in products) p.code: p};
  final lines = <({ProductEntity product, int quantity})>[];
  final missing = <String>[];
  for (final spec in basket.items) {
    final product = byCode[spec.productCode];
    if (product == null) {
      missing.add(spec.productCode);
    } else {
      lines.add((product: product, quantity: spec.quantity));
    }
  }
  return ResolvedBasket(
    basket: basket,
    lines: lines,
    missingCodes: missing,
  );
}

/// Fallback basket composed from real data: best-selling
/// first (server order), then featured, then the rest of the
/// catalogue, distinct products, quantity 1, at most
/// [maxItems]. Returns null when the catalogue is empty.
WeeklyBasket? composeFallbackBasket({
  required List<ProductEntity> bestSelling,
  required List<ProductEntity> products,
  int maxItems = 6,
}) {
  final seen = <String>{};
  final items = <BasketItemSpec>[];
  void take(Iterable<ProductEntity> source) {
    for (final product in source) {
      if (items.length >= maxItems) return;
      if (product.code.trim().isEmpty) continue;
      if (!seen.add(product.code)) continue;
      items.add(BasketItemSpec(productCode: product.code));
    }
  }

  take(bestSelling);
  take(products.where((p) => p.isFeaturedItem));
  take(products);
  if (items.isEmpty) return null;
  return WeeklyBasket(
    id: 'fallback-weekly-basket',
    items: items,
    isFallback: true,
  );
}

/// Baskets to show: usable stored baskets first; when the
/// collection is empty/unusable, the composed fallback.
List<ResolvedBasket> basketsToShow({
  required List<WeeklyBasket> stored,
  required List<ProductEntity> bestSelling,
  required List<ProductEntity> products,
}) {
  final resolved = stored
      .map((basket) => resolveBasket(basket, products))
      .where((basket) => !basket.isEmpty)
      .toList();
  if (resolved.isNotEmpty) return resolved;
  final fallback = composeFallbackBasket(
    bestSelling: bestSelling,
    products: products,
  );
  if (fallback == null) return const [];
  final resolvedFallback = resolveBasket(fallback, products);
  return resolvedFallback.isEmpty ? const [] : [resolvedFallback];
}

class BasketMergeResult {
  const BasketMergeResult({
    required this.cart,
    required this.addedQuantity,
  });

  final CartEntity cart;
  final int addedQuantity;
}

/// Merges a whole resolved basket into [current], adding
/// quantities onto matching lines (default ripeness/unit).
/// The input cart is not mutated.
BasketMergeResult mergeBasketIntoCart({
  required CartEntity current,
  required ResolvedBasket basket,
}) {
  final items = current.cartItems
      .map((item) => item.copyWithQuantity(item.quantity))
      .toList();
  final cart = CartEntity(items);
  var added = 0;
  for (final line in basket.lines) {
    // Stock-capped: report only what actually entered.
    added += cart.addCartItem(
      CartItemEntity(
        productEntity: line.product,
        quantity: line.quantity,
      ),
    );
  }
  return BasketMergeResult(cart: cart, addedQuantity: added);
}
