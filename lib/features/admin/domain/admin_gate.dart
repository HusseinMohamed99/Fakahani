/// Admin access gate (Phase 4 PR4).
///
/// Primary signal: the additive `isAdmin` boolean on the
/// Firestore user document (`users/{uid}.isAdmin == true`),
/// set manually in the Firebase console — the app never
/// grants it. Secondary signal: the compile-time allowlist
/// below, empty by default; add a uid or email here only as
/// a deliberate code change. Firestore security rules remain
/// the real enforcement and are the owner's Firebase step;
/// this gate only controls what the UI shows and opens.
library;

/// Uids allowed into admin regardless of the user document.
/// Empty by default.
const Set<String> adminAllowlistUids = <String>{};

/// Emails (lowercase) allowed into admin regardless of the
/// user document. The owner's admin account.
const Set<String> adminAllowlistEmails = <String>{
  'hussein.mohamed.software@gmail.com',
};

/// Pure gate decision. [documentIsAdmin] is the `isAdmin`
/// field read from the user document (null when the document
/// or field is absent/unreadable). [cachedIsAdmin] is the
/// flag cached at sign-in, used only when the document could
/// not be read at all ([documentReadable] false), so an
/// offline admin is not locked out while a readable document
/// that says `false` always wins over a stale cache.
bool isAdminUser({
  bool? documentIsAdmin,
  bool documentReadable = true,
  bool cachedIsAdmin = false,
  String? uid,
  String? email,
  Set<String> allowlistUids = adminAllowlistUids,
  Set<String> allowlistEmails = adminAllowlistEmails,
}) {
  final String normalizedUid = (uid ?? '').trim();
  if (normalizedUid.isNotEmpty && allowlistUids.contains(normalizedUid)) {
    return true;
  }
  final String normalizedEmail = (email ?? '').trim().toLowerCase();
  if (normalizedEmail.isNotEmpty && allowlistEmails.contains(normalizedEmail)) {
    return true;
  }
  if (documentReadable) return documentIsAdmin == true;
  return cachedIsAdmin;
}
