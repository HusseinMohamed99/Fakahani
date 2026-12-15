/// Additive Phase 4 PR3 product options: ripeness choice,
/// selling unit, and tolerant parsing helpers for the optional
/// Firestore fields (harvest, origin, tips, unit pricing,
/// seasonal offers). Nothing here invents data: absent fields
/// parse to null and the UI hides the related section.
library;

/// How ripe the customer wants the fruit. Stored on the cart
/// line and the order item snapshot; [readyToEat] is the
/// default for every existing flow.
enum RipenessChoice {
  readyToEat,
  ripenAtHome;

  /// Value written to Firestore / local cart storage.
  String get storageValue => name;

  static RipenessChoice parse(Object? raw) {
    final normalized = (raw?.toString() ?? '').toLowerCase().replaceAll(
      RegExp(r'[\s_\-]'),
      '',
    );
    return switch (normalized) {
      'ripenathome' ||
      'ripen' ||
      'unripe' ||
      'green' => RipenessChoice.ripenAtHome,
      _ => RipenessChoice.readyToEat,
    };
  }
}

/// Selling unit for a product / cart line.
enum ProductUnit {
  kg,
  piece;

  String get storageValue => name;

  /// Tolerant parser: `kg`, `kilo`, `كيلو` -> [kg];
  /// `piece`, `pc`, `حبة`, `قطعة` -> [piece]; else null.
  static ProductUnit? parse(Object? raw) {
    final normalized = (raw?.toString() ?? '').trim().toLowerCase();
    return switch (normalized) {
      'kg' || 'kilo' || 'kilogram' || 'كيلو' || 'كجم' => ProductUnit.kg,
      'piece' ||
      'pc' ||
      'pcs' ||
      'unit' ||
      'حبة' ||
      'قطعة' => ProductUnit.piece,
      _ => null,
    };
  }
}

/// Parses an optional date stored as a Firestore Timestamp
/// (anything with `toDate()`), an ISO-8601 string, epoch
/// milliseconds, or a `{seconds, nanoseconds}` map. Returns
/// null for anything unrecognized instead of throwing.
DateTime? parseOptionalDate(Object? raw) {
  if (raw == null) return null;
  if (raw is DateTime) return raw;
  if (raw is num) {
    return DateTime.fromMillisecondsSinceEpoch(raw.toInt());
  }
  if (raw is String) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return DateTime.tryParse(trimmed);
  }
  if (raw is Map) {
    final seconds = raw['seconds'] ?? raw['_seconds'];
    if (seconds is num) {
      final nanos = raw['nanoseconds'] ?? raw['_nanoseconds'];
      final millis =
          seconds.toInt() * 1000 +
          (nanos is num ? nanos.toInt() ~/ 1000000 : 0);
      return DateTime.fromMillisecondsSinceEpoch(millis);
    }
    return null;
  }
  try {
    final dynamic value = raw;
    final result = value.toDate();
    if (result is DateTime) return result;
  } catch (_) {
    // Not a Timestamp-like object; treat as absent.
  }
  return null;
}

/// Optional number: accepts num or a numeric string.
double? parseOptionalNum(Object? raw) {
  if (raw is num) return raw.toDouble();
  if (raw is String) return double.tryParse(raw.trim());
  return null;
}

/// Optional non-empty string.
String? parseOptionalString(Object? raw) {
  final value = raw?.toString().trim() ?? '';
  return value.isEmpty ? null : value;
}

/// Picks the localized variant of an optional ar/en field,
/// falling back to the other language, then to a shared
/// single-language field.
String? localizedOptional({
  required bool isArabic,
  String? arabic,
  String? english,
  String? shared,
}) {
  final primary = isArabic ? arabic : english;
  final secondary = isArabic ? english : arabic;
  return parseOptionalString(primary) ??
      parseOptionalString(secondary) ??
      parseOptionalString(shared);
}
