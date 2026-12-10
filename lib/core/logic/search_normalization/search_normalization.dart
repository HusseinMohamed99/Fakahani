/// Case-insensitive, Arabic-aware search normalization.
///
/// Pure logic, no Flutter/Firebase, so every rule is unit
/// tested. The same normalization is applied to the query and
/// to the catalogue text, so a customer typing "تفاحه",
/// "تُفَّاحَة" or "APPLE" finds the product stored as "تفاحة"
/// or "Apple".
///
/// Rules:
/// - Latin letters are lower-cased.
/// - Arabic diacritics (tashkeel, U+064B..U+065F and U+0670)
///   and the tatweel/kashida (U+0640) are removed.
/// - ة folds to ه, ى folds to ي, ئ folds to ي, ؤ folds to و.
/// - إ / أ / آ / ٱ fold to ا.
/// - Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩) fold to 0-9.
/// - Runs of whitespace collapse to one space; ends trimmed.
String normalizeSearchText(String input) {
  final buffer = StringBuffer();
  var lastWasSpace = true; // also trims leading whitespace
  for (final rune in input.runes) {
    final mapped = _mapRune(rune);
    if (mapped == null) continue; // dropped character
    if (mapped == 0x20) {
      if (lastWasSpace) continue;
      lastWasSpace = true;
      buffer.writeCharCode(mapped);
      continue;
    }
    lastWasSpace = false;
    buffer.writeCharCode(mapped);
  }
  var result = buffer.toString();
  if (result.endsWith(' ')) {
    result = result.substring(0, result.length - 1);
  }
  return result.toLowerCase();
}

/// Whether [haystack] contains [query] after both sides are
/// normalized. An empty (or whitespace/diacritic-only) query
/// matches everything, mirroring "no search typed yet".
bool searchTextMatches(String haystack, String query) {
  final normalizedQuery = normalizeSearchText(query);
  if (normalizedQuery.isEmpty) return true;
  return normalizeSearchText(haystack).contains(normalizedQuery);
}

/// Whether any of [fields] matches [query] (normalized).
/// Null/empty fields are skipped; an empty query matches.
bool anySearchFieldMatches(Iterable<String?> fields, String query) {
  final normalizedQuery = normalizeSearchText(query);
  if (normalizedQuery.isEmpty) return true;
  for (final field in fields) {
    if (field == null || field.isEmpty) continue;
    if (normalizeSearchText(field).contains(normalizedQuery)) {
      return true;
    }
  }
  return false;
}

int? _mapRune(int rune) {
  // Tashkeel + superscript alef + tatweel: dropped.
  if (rune >= 0x064B && rune <= 0x065F) return null;
  if (rune == 0x0670 || rune == 0x0640) return null;
  // Arabic-Indic digits to western digits.
  if (rune >= 0x0660 && rune <= 0x0669) return 0x30 + (rune - 0x0660);
  if (rune >= 0x06F0 && rune <= 0x06F9) return 0x30 + (rune - 0x06F0);
  switch (rune) {
    case 0x0629: // ة -> ه
      return 0x0647;
    case 0x0649: // ى -> ي
    case 0x0626: // ئ -> ي
      return 0x064A;
    case 0x0624: // ؤ -> و
      return 0x0648;
    case 0x0625: // إ -> ا
    case 0x0623: // أ -> ا
    case 0x0622: // آ -> ا
    case 0x0671: // ٱ -> ا
      return 0x0627;
  }
  // Any whitespace (space, tab, newline, NBSP) becomes a
  // single plain space; collapsing happens in the caller.
  if (rune == 0x20 ||
      rune == 0x09 ||
      rune == 0x0A ||
      rune == 0x0D ||
      rune == 0x00A0) {
    return 0x20;
  }
  return rune;
}
