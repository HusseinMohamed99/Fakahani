import 'dart:convert';
import 'dart:typed_data';

/// Review photo storage.
///
/// `firebase_storage` is not a dependency (and the new clean
/// Firebase project is not wired yet), so a picked photo is
/// compressed by the picker and stored inline as a base64
/// data URI in the review's `photoUrl` field, under a strict
/// size cap. When Firebase Storage lands, only the encoder
/// changes: display already handles both data URIs and
/// network URLs.
const int maxReviewPhotoBytes = 120 * 1024;

const String _prefix = 'data:image/jpeg;base64,';

/// Encodes [bytes] as a data URI, or returns null when the
/// photo is empty or over [maxReviewPhotoBytes].
String? encodeReviewPhoto(Uint8List bytes) {
  if (bytes.isEmpty || bytes.length > maxReviewPhotoBytes) {
    return null;
  }
  return '$_prefix${base64Encode(bytes)}';
}

bool isReviewPhotoDataUri(String? value) =>
    value != null && value.startsWith('data:image/');

/// Decodes a data-URI review photo; null for network URLs
/// or malformed data.
Uint8List? decodeReviewPhoto(String? value) {
  if (!isReviewPhotoDataUri(value)) return null;
  final comma = value!.indexOf(',');
  if (comma < 0) return null;
  try {
    return base64Decode(value.substring(comma + 1));
  } on FormatException {
    return null;
  }
}
