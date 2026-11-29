/// Builds and reads the text stored inside a member's QR code.
///
/// The QR holds only `gympass:<uid>`. It contains no personal data; staff
/// look up the member in Firestore, which is protected by security rules.
class QrPayload {
  QrPayload._();

  static const String _prefix = 'gympass:';

  static String encode(String uid) => '$_prefix$uid';

  /// Returns the uid inside a GymPass QR code, or null for any other QR code.
  static String? decode(String? raw) {
    if (raw == null) return null;
    final text = raw.trim();
    if (!text.startsWith(_prefix)) return null;
    final uid = text.substring(_prefix.length);
    // Firebase UIDs are 1-128 letters and digits.
    if (!RegExp(r'^[A-Za-z0-9]{1,128}$').hasMatch(uid)) return null;
    return uid;
  }
}
