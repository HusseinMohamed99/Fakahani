import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/product_options.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/product_extras/product_extras.dart';
import 'package:flutter/material.dart';

/// Localized labels for the Phase 4 PR3 product options,
/// shared by cards, details, cart, checkout and orders so
/// every surface says the same thing in ar/en.

bool isArabicLocale(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar';

String ripenessLabel(BuildContext context, RipenessChoice choice) {
  final localization = context.localization;
  return switch (choice) {
    RipenessChoice.readyToEat => localization.ripeness_ready,
    RipenessChoice.ripenAtHome =>
      localization.ripeness_ripen_at_home,
  };
}

String unitLabel(BuildContext context, ProductUnit unit) {
  final localization = context.localization;
  return switch (unit) {
    ProductUnit.kg => localization.unit_kg,
    ProductUnit.piece => localization.unit_piece,
  };
}

String perUnitLabel(BuildContext context, ProductUnit unit) {
  final localization = context.localization;
  return switch (unit) {
    ProductUnit.kg => localization.per_kg,
    ProductUnit.piece => localization.per_piece,
  };
}

/// "Harvested today · Menofia" style label, or null when the
/// product carries no recent harvest/origin data.
String? harvestOriginLabel(
  BuildContext context,
  ProductEntity product, {
  DateTime? now,
}) {
  final localization = context.localization;
  final parts = <String>[];
  final age = harvestAge(product.harvestDate, now ?? DateTime.now());
  if (age == HarvestAge.today) {
    parts.add(localization.harvested_today);
  } else if (age == HarvestAge.yesterday) {
    parts.add(localization.harvested_yesterday);
  }
  final origin = product.originFor(
    isArabic: isArabicLocale(context),
  );
  if (origin != null) parts.add(origin);
  return parts.isEmpty ? null : parts.join(' · ');
}

/// "Ends in 2d 3h" for a live offer with an end date, else
/// null (no invented deadline).
String? offerCountdownLabel(
  BuildContext context,
  ProductEntity product, {
  DateTime? now,
}) {
  final parts = offerCountdownParts(product.offerEndsAt, now: now);
  if (parts == null) return null;
  final localization = context.localization;
  final segments = <String>[
    if (parts.days > 0)
      '${parts.days}${localization.countdown_days}',
    if (parts.hours > 0)
      '${parts.hours}${localization.countdown_hours}',
    if (parts.days == 0 && parts.minutes > 0)
      '${parts.minutes}${localization.countdown_minutes}',
  ];
  if (segments.isEmpty) return null;
  return '${localization.offer_ends_in} ${segments.join(' ')}';
}

/// Ripeness tip: the product's stored tip when present, else
/// the generic tip for its fruit family.
String ripenessTipLabel(
  BuildContext context,
  ProductEntity product,
) {
  final stored = product.ripenessTipFor(
    isArabic: isArabicLocale(context),
  );
  if (stored != null) return stored;
  final localization = context.localization;
  return switch (fruitTipKindFor(product)) {
    FruitTipKind.banana => localization.tip_banana_ripeness,
    FruitTipKind.mango => localization.tip_mango_ripeness,
    FruitTipKind.avocado => localization.tip_avocado_ripeness,
    FruitTipKind.berries => localization.tip_berries_ripeness,
    FruitTipKind.citrus => localization.tip_citrus_ripeness,
    FruitTipKind.melon => localization.tip_melon_ripeness,
    FruitTipKind.applePear => localization.tip_apple_pear_ripeness,
    FruitTipKind.stoneFruit => localization.tip_stone_ripeness,
    FruitTipKind.grapes => localization.tip_grapes_ripeness,
    FruitTipKind.generic => localization.tip_generic_ripeness,
  };
}

/// Storage tip: stored tip first, generic family tip else.
String storageTipLabel(
  BuildContext context,
  ProductEntity product,
) {
  final stored = product.storageTipFor(
    isArabic: isArabicLocale(context),
  );
  if (stored != null) return stored;
  final localization = context.localization;
  return switch (fruitTipKindFor(product)) {
    FruitTipKind.banana => localization.tip_banana_storage,
    FruitTipKind.mango => localization.tip_mango_storage,
    FruitTipKind.avocado => localization.tip_avocado_storage,
    FruitTipKind.berries => localization.tip_berries_storage,
    FruitTipKind.citrus => localization.tip_citrus_storage,
    FruitTipKind.melon => localization.tip_melon_storage,
    FruitTipKind.applePear => localization.tip_apple_pear_storage,
    FruitTipKind.stoneFruit => localization.tip_stone_storage,
    FruitTipKind.grapes => localization.tip_grapes_storage,
    FruitTipKind.generic => localization.tip_generic_storage,
  };
}
