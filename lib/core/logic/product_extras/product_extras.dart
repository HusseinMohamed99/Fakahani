import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/product_options.dart';

/// Phase 4 PR3 pure logic: harvest-of-today filtering,
/// seasonal offers + countdown, per-kg/per-piece pricing and
/// generic ripeness/storage tips. No Firebase or widget code,
/// so every rule is unit-testable. Nothing is invented: a
/// section exists only when the product data carries it.

/// How fresh a harvest date is, by calendar day.
enum HarvestAge { today, yesterday }

/// Calendar-day age of [harvestDate] relative to [now]:
/// [HarvestAge.today], [HarvestAge.yesterday], or null when
/// older, in the future, or absent.
HarvestAge? harvestAge(DateTime? harvestDate, DateTime now) {
  if (harvestDate == null) return null;
  final harvestDay =
      DateTime(harvestDate.year, harvestDate.month, harvestDate.day);
  final today = DateTime(now.year, now.month, now.day);
  final difference = today.difference(harvestDay).inDays;
  return switch (difference) {
    0 => HarvestAge.today,
    1 => HarvestAge.yesterday,
    _ => null,
  };
}

/// Products harvested today or yesterday, freshest first.
/// Empty when no product carries a recent harvest date, so
/// the home section hides itself.
List<ProductEntity> harvestProducts(
  List<ProductEntity> products, {
  DateTime? now,
}) {
  final reference = now ?? DateTime.now();
  final fresh = products
      .where((p) => harvestAge(p.harvestDate, reference) != null)
      .toList();
  fresh.sort(
    (a, b) => b.harvestDate!.compareTo(a.harvestDate!),
  );
  return fresh;
}

/// Whether the stored offer is live at [now]: an offer price
/// below the regular price, or the seasonal flag, and not
/// past its end date. An expired offer is not an offer.
bool hasActiveOffer(ProductEntity product, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final endsAt = product.offerEndsAt;
  if (endsAt != null && !reference.isBefore(endsAt)) {
    return false;
  }
  final offerPrice = product.offerPrice;
  if (offerPrice != null &&
      offerPrice > 0 &&
      offerPrice < product.price) {
    return true;
  }
  return product.isSeasonalOffer;
}

/// The price actually charged/displayed: the stored offer
/// price while the offer is live, else the regular price.
double effectivePrice(ProductEntity product, {DateTime? now}) {
  final offerPrice = product.offerPrice;
  if (offerPrice != null &&
      hasActiveOffer(product, now: now) &&
      offerPrice > 0 &&
      offerPrice < product.price) {
    return offerPrice;
  }
  return product.price.toDouble();
}

/// Seasonal offers for the home section: live offers only,
/// soonest-ending first (no end date last). Empty hides the
/// section; featured products are NOT relabeled as offers.
List<ProductEntity> seasonalOffers(
  List<ProductEntity> products, {
  DateTime? now,
}) {
  final reference = now ?? DateTime.now();
  final offers = products
      .where((p) => hasActiveOffer(p, now: reference))
      .toList();
  offers.sort((a, b) {
    final aEnd = a.offerEndsAt;
    final bEnd = b.offerEndsAt;
    if (aEnd == null && bEnd == null) return 0;
    if (aEnd == null) return 1;
    if (bEnd == null) return -1;
    return aEnd.compareTo(bEnd);
  });
  return offers;
}

/// Remaining offer time split for localized display, or null
/// when there is no end date or it already passed.
({int days, int hours, int minutes})? offerCountdownParts(
  DateTime? endsAt, {
  DateTime? now,
}) {
  if (endsAt == null) return null;
  final remaining = endsAt.difference(now ?? DateTime.now());
  if (remaining.isNegative || remaining == Duration.zero) {
    return null;
  }
  return (
    days: remaining.inDays,
    hours: remaining.inHours % 24,
    minutes: remaining.inMinutes % 60,
  );
}

/// One purchasable unit option with its real stored price.
class UnitPriceOption {
  const UnitPriceOption({required this.unit, required this.price});

  final ProductUnit unit;
  final double price;
}

/// Unit options the customer can choose from. Both options
/// appear only when both prices are stored; a single stored
/// unit price (or the declared unit) yields one option; with
/// no unit data at all the historic behaviour stands: the
/// regular/offer price per kg.
List<UnitPriceOption> unitPriceOptions(
  ProductEntity product, {
  DateTime? now,
}) {
  final options = <UnitPriceOption>[];
  final perKg = product.pricePerKg;
  final perPiece = product.pricePerPiece;
  if (perKg != null && perKg > 0) {
    options.add(UnitPriceOption(unit: ProductUnit.kg, price: perKg));
  }
  if (perPiece != null && perPiece > 0) {
    options.add(
      UnitPriceOption(unit: ProductUnit.piece, price: perPiece),
    );
  }
  if (options.isNotEmpty) return options;
  return [
    UnitPriceOption(
      unit: product.defaultUnit,
      price: effectivePrice(product, now: now),
    ),
  ];
}

/// Price for [unit] on [product], falling back to the
/// effective price when that unit has no stored price.
double priceForUnit(
  ProductEntity product,
  ProductUnit unit, {
  DateTime? now,
}) {
  for (final option in unitPriceOptions(product, now: now)) {
    if (option.unit == unit) return option.price;
  }
  return effectivePrice(product, now: now);
}

/// Generic tip families, matched by product name keywords
/// (Arabic + English). The UI maps each kind to localized
/// ripeness/storage strings; a product's own stored tips
/// always win over the generic ones.
enum FruitTipKind {
  banana,
  mango,
  avocado,
  berries,
  citrus,
  melon,
  applePear,
  stoneFruit,
  grapes,
  generic,
}

const Map<FruitTipKind, List<String>> _tipKeywords = {
  FruitTipKind.banana: ['banana', 'موز'],
  FruitTipKind.mango: ['mango', 'مانجو', 'مانجا'],
  FruitTipKind.avocado: ['avocado', 'أفوكادو', 'افوكادو'],
  FruitTipKind.berries: [
    'strawberr',
    'blueberr',
    'raspberr',
    'blackberr',
    'فراولة',
    'توت',
  ],
  FruitTipKind.citrus: [
    'orange',
    'lemon',
    'lime',
    'mandarin',
    'grapefruit',
    'برتقال',
    'ليمون',
    'يوسفي',
    'جريب',
  ],
  FruitTipKind.melon: [
    'watermelon',
    'melon',
    'cantaloupe',
    'بطيخ',
    'شمام',
    'كنتالوب',
  ],
  FruitTipKind.applePear: ['apple', 'pear', 'تفاح', 'كمثرى', 'كمثري'],
  FruitTipKind.stoneFruit: [
    'peach',
    'apricot',
    'plum',
    'nectarine',
    'خوخ',
    'مشمش',
    'برقوق',
    'نكتارين',
  ],
  FruitTipKind.grapes: ['grape', 'عنب'],
};

/// Tip family for [product] by name keywords; [FruitTipKind
/// .generic] when nothing matches.
FruitTipKind fruitTipKindFor(ProductEntity product) {
  final name = product.name.toLowerCase();
  for (final entry in _tipKeywords.entries) {
    if (entry.value.any(name.contains)) return entry.key;
  }
  return FruitTipKind.generic;
}
