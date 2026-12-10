/// The digits a customer's keyboard can produce, as the ASCII digits the
/// backend compares.
///
/// An Arabic keyboard types «٣٩٠٢٨٢» and a Latin one types «390282»; the
/// server keeps one string for the code, so the app turns whatever arrived
/// into ASCII before it sends it. Anything that is not a digit is left alone,
/// which makes this safe on an address as well as on a code.
String normalizeDigits(String input) {
  final out = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      // Arabic-Indic: ٠..٩
      out.writeCharCode(0x30 + rune - 0x0660);
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      // Extended Arabic-Indic (Persian): ۰..۹
      out.writeCharCode(0x30 + rune - 0x06F0);
    } else {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}
