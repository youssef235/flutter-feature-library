/// One rule for a mobile number, mirroring the server's `PhoneNumbers` so the
/// confirmation screen refuses here what the server would refuse anyway.
///
/// It accepts the shapes people here actually type: the local Egyptian form
/// (`01xxxxxxxxx`), the same number with a country code (`+20`, `0020`, with
/// or without the leading zero), and any other country's number written with
/// its code. Spaces, dashes, dots and brackets are removed, and what is kept
/// is the number in one form.
///
/// Returns null for what is not a number: letters, one digit repeated, a
/// number longer than E.164 allows, or a value with no country code or trunk
/// zero. A blank value is null too: "no number" is not a bad number, and the
/// caller decides whether it is required.
String? normalizeCustomerPhone(String raw) {
  var cleaned = raw.trim().replaceAll(RegExp(r'[\s()\-.]'), '');
  if (cleaned.startsWith('00')) cleaned = '+${cleaned.substring(2)}';
  if (cleaned.isEmpty) return null;
  // The local form: 01 and nine more digits.
  if (RegExp(r'^01[0-9]{9}$').hasMatch(cleaned)) return cleaned;
  // The same number with its country code, with or without the trunk zero.
  if (RegExp(r'^\+20(0)?1[0-9]{9}$').hasMatch(cleaned)) return cleaned;
  // Any other country: a plus, a code that does not start with zero, and
  // E.164's eight to fifteen digits in all.
  if (!RegExp(r'^\+[1-9][0-9]{7,14}$').hasMatch(cleaned)) return null;
  // 11111111111 is not a phone number: one digit repeated is junk.
  final distinct = cleaned.substring(1).split('').toSet();
  return distinct.length > 1 ? cleaned : null;
}
