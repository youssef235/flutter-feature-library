import 'package:banna_app/fonts.dart';
import 'package:flutter_test/flutter_test.dart';

/// The families the first frame can name are loaded before `runApp`, and every
/// one of them is a network round trip for a font file. Loading them one after
/// another put seven round trips in a queue in front of the first paint:
/// measured 30 Dec 2026, that queue held a warm store preview's first frame
/// for 3.4s of 17.9s. These tests keep the set the same and keep the waiting
/// overlapping.
void main() {
  test('every family the first frame can name is loaded', () async {
    final families = primaryFontFamilies();
    expect(families.length, greaterThan(1));
    final loaded = <String>[];
    await loadPrimaryFonts(
      load: (family) async {
        loaded.add(family);
      },
    );
    expect(loaded.toSet(), families);
  });

  test('they load together, not one after another', () async {
    final families = primaryFontFamilies();
    var inFlight = 0;
    var peak = 0;
    await loadPrimaryFonts(
      load: (family) async {
        inFlight++;
        if (inFlight > peak) peak = inFlight;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        inFlight--;
      },
    );
    expect(
      peak,
      families.length,
      reason: 'a family that waits for the one before it is the serialised '
          'load this test exists to stop',
    );
  });
}
