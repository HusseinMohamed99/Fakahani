import 'package:fakahani/features/checkout/domain/entities/checkout_rewards.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';

/// Pure admin form validation (Phase 4 PR4). Validators
/// return the list of problems found (empty = valid); the UI
/// maps each problem to a localized message. Nothing here
/// touches Firestore, so every rule is unit-testable.

enum AdminFormError {
  nameRequired,
  codeRequired,
  codeInvalid,
  priceInvalid,
  stockInvalid,
  imageUrlInvalid,
  offerPriceInvalid,
  dateInvalid,
  couponDiscountRequired,
  couponPercentInvalid,
  couponFixedInvalid,
  couponMinInvalid,
  couponCapInvalid,
  basketItemsRequired,
  basketItemInvalid,
}

/// Product form values as typed by the admin (already parsed
/// numbers; null = field left empty / unparsable, with
/// [priceText] kept so an empty price and a bad price are
/// both reported the same honest way).
class ProductFormInput {
  const ProductFormInput({
    required this.name,
    required this.code,
    required this.price,
    this.stock,
    this.imageUrl = '',
    this.offerPrice,
    this.harvestDateText = '',
    this.offerEndsAtText = '',
  });

  final String name;
  final String code;
  final double? price;
  final int? stock;
  final String imageUrl;
  final double? offerPrice;
  final String harvestDateText;
  final String offerEndsAtText;
}

List<AdminFormError> validateProductForm(ProductFormInput input) {
  final List<AdminFormError> errors = <AdminFormError>[];
  if (input.name.trim().isEmpty) errors.add(AdminFormError.nameRequired);
  final String code = input.code.trim();
  if (code.isEmpty) {
    errors.add(AdminFormError.codeRequired);
  } else if (code.contains('/') || code.contains(' ')) {
    // The code doubles as the Firestore document id for new
    // products, so it must be a single path segment.
    errors.add(AdminFormError.codeInvalid);
  }
  final double? price = input.price;
  if (price == null || price <= 0) errors.add(AdminFormError.priceInvalid);
  final int? stock = input.stock;
  if (stock != null && stock < 0) errors.add(AdminFormError.stockInvalid);
  final String imageUrl = input.imageUrl.trim();
  if (imageUrl.isNotEmpty &&
      !imageUrl.startsWith('http://') &&
      !imageUrl.startsWith('https://')) {
    errors.add(AdminFormError.imageUrlInvalid);
  }
  final double? offer = input.offerPrice;
  if (offer != null && (offer <= 0 || (price != null && offer >= price))) {
    errors.add(AdminFormError.offerPriceInvalid);
  }
  if (input.harvestDateText.trim().isNotEmpty &&
      DateTime.tryParse(input.harvestDateText.trim()) == null) {
    errors.add(AdminFormError.dateInvalid);
  }
  if (input.offerEndsAtText.trim().isNotEmpty &&
      DateTime.tryParse(input.offerEndsAtText.trim()) == null) {
    errors.add(AdminFormError.dateInvalid);
  }
  return errors;
}

class CouponFormInput {
  const CouponFormInput({
    required this.code,
    this.percentOff,
    this.fixedOff,
    this.minSubtotal = 0,
    this.maxDiscount,
    this.expiresAtText = '',
  });

  final String code;
  final double? percentOff;
  final double? fixedOff;
  final double minSubtotal;
  final double? maxDiscount;
  final String expiresAtText;
}

List<AdminFormError> validateCouponForm(CouponFormInput input) {
  final List<AdminFormError> errors = <AdminFormError>[];
  final String code = Coupon.normalizeCode(input.code);
  if (code.isEmpty) {
    errors.add(AdminFormError.codeRequired);
  } else if (code.contains('/') || code.contains(' ')) {
    errors.add(AdminFormError.codeInvalid);
  }
  final double? percent = input.percentOff;
  final double? fixed = input.fixedOff;
  final bool hasPercent = percent != null && percent > 0;
  final bool hasFixed = fixed != null && fixed > 0;
  if (!hasPercent && !hasFixed) {
    errors.add(AdminFormError.couponDiscountRequired);
  }
  if (percent != null && (percent <= 0 || percent > 100)) {
    errors.add(AdminFormError.couponPercentInvalid);
  }
  if (fixed != null && fixed <= 0) {
    errors.add(AdminFormError.couponFixedInvalid);
  }
  if (input.minSubtotal < 0) errors.add(AdminFormError.couponMinInvalid);
  final double? cap = input.maxDiscount;
  if (cap != null && cap <= 0) errors.add(AdminFormError.couponCapInvalid);
  if (input.expiresAtText.trim().isNotEmpty &&
      DateTime.tryParse(input.expiresAtText.trim()) == null) {
    errors.add(AdminFormError.dateInvalid);
  }
  return errors;
}

class BasketFormInput {
  const BasketFormInput({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.itemsText,
    this.price,
  });

  final String id;
  final String nameAr;
  final String nameEn;

  /// One item per line: `productCode` or `productCode x qty`.
  final String itemsText;
  final double? price;
}

/// Parses the basket items text. Returns null when any
/// non-empty line is malformed (reported, never dropped).
List<BasketItemSpec>? parseBasketItems(String text) {
  final List<BasketItemSpec> items = <BasketItemSpec>[];
  for (final String rawLine in text.split('\n')) {
    final String line = rawLine.trim();
    if (line.isEmpty) continue;
    // `code` or `code x qty` (spaces around the x, so codes
    // containing the letter x still parse).
    final RegExpMatch? match = RegExp(
      r'^(\S+)(?:\s+[xX×]\s+(\d+))?$',
    ).firstMatch(line);
    if (match == null) return null;
    final int quantity = int.tryParse(match.group(2) ?? '1') ?? 0;
    if (quantity <= 0) return null;
    items.add(
      BasketItemSpec(productCode: match.group(1)!, quantity: quantity),
    );
  }
  return items;
}

List<AdminFormError> validateBasketForm(BasketFormInput input) {
  final List<AdminFormError> errors = <AdminFormError>[];
  if (input.nameAr.trim().isEmpty && input.nameEn.trim().isEmpty) {
    errors.add(AdminFormError.nameRequired);
  }
  final String id = input.id.trim();
  if (id.isEmpty) {
    errors.add(AdminFormError.codeRequired);
  } else if (id.contains('/') || id.contains(' ')) {
    errors.add(AdminFormError.codeInvalid);
  }
  final List<BasketItemSpec>? items = parseBasketItems(input.itemsText);
  if (items == null) {
    errors.add(AdminFormError.basketItemInvalid);
  } else if (items.isEmpty) {
    errors.add(AdminFormError.basketItemsRequired);
  }
  final double? price = input.price;
  if (price != null && price <= 0) errors.add(AdminFormError.priceInvalid);
  return errors;
}
