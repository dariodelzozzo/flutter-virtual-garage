/// Converts a text such as "450", "450,5" or "450.50" to cents.
///
/// Returns null if the text is not a valid amount. It works on the digits
/// without using double, so there are no rounding errors.
int? parseAmountCents(String text) {
  final match = RegExp(r'^(\d{1,9})(?:[.,](\d{1,2}))?$').firstMatch(text.trim());
  if (match == null) return null;

  final units = int.parse(match.group(1)!);
  // "450,5" means 50 cents, not 5.
  final cents = int.parse((match.group(2) ?? '').padRight(2, '0'));
  return units * 100 + cents;
}
