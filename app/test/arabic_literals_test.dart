/// A guard for the language campaign: a screen draws its words from its
/// feature's string catalogue, never from an Arabic literal typed into the
/// widget.
///
/// The campaign translated every feature, and this test keeps the next widget
/// from putting Arabic back. It reads the presentation layer only, because
/// that is where a word on screen is drawn; the domain keeps stored words
/// (review tags, quick replies) on purpose, in the language the server stores.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Arabic that belongs in the presentation layer, with the reason it does.
const _allowed = {
  'features/store_catalog/lib/src/presentation/screens/store_product_screen.dart':
      'reads a colour name the server sends in Arabic to pick a swatch',
  'features/store_catalog/lib/src/presentation/screens/store_reviews_screen.dart':
      'a default size and the avatar letter when the server sends no name',
  'features/store_catalog/lib/src/presentation/screens/store_categories_screen.dart':
      'joins a breadcrumb with a separator',
  'features/favorites/lib/src/presentation/screens/favorites_screen.dart':
      'reads the server name in Arabic to pick an icon',
  'features/addresses/lib/src/presentation/screens/addresses_screen.dart':
      'reads the saved label in Arabic to pick an icon',
  'features/orders/lib/src/presentation/widgets/orders_format.dart':
      'reads the dish name in Arabic to pick an icon',
  'features/store_coupons/lib/src/presentation/screens/store_coupons_screen.dart':
      'parses the server text (شحن, ٪) instead of showing it',
  'features/store_support/lib/src/presentation/screens/store_support_screen.dart':
      'the quick replies the chat stores, mapped to the screen word by '
      'StoreSupportStrings.quickReply',
  'features/support/lib/src/presentation/screens/support_screen.dart':
      'the quick replies the chat stores, mapped by SupportStrings.quickReply',
  'features/orders/lib/src/presentation/screens/order_detail_screen.dart':
      'the step label the server sends for a paid online order',
  'features/auth/lib/src/presentation/widgets/dial_codes.dart':
      'the country names the dial-code list carries, with their English names '
      'in the same row',
  'features/booking_catalog/lib/src/presentation/widgets/booking_format.dart':
      'reads Arabic-Indic digits and the Arabic decimal mark to format a price',
  'features/booking_flow/lib/src/presentation/widgets/flow_format.dart':
      'reads the server\'s Arabic time and decimal marks to format a value',
  'features/booking_flow/lib/src/presentation/screens/booking_slots_screen.dart':
      'reads the server\'s Arabic slot labels into minutes',
  'features/settings/lib/src/presentation/screens/settings_screen.dart':
      'the language picker names each language in itself (English / العربية)',
  'features/booking_reminders/lib/src/presentation/screens/booking_reminders_screen.dart':
      'reads the server title in Arabic to pick an icon',
  'features/store_cart/lib/src/presentation/cubit/store_cart_state.dart':
      'the payment label the server sends, matched against its own list',
};

final _arabic = RegExp(r'[\u0600-\u06FF]');

/// The line without its comment, so a doc comment that quotes a design's
/// Arabic does not count as a word on screen.
String _code(String line) {
  final trimmed = line.trimLeft();
  if (trimmed.startsWith('//')) return '';
  final quote = line.indexOf('//');
  return quote < 0 ? line : line.substring(0, quote);
}

void main() {
  test('no screen types an Arabic word the catalogue does not own', () {
    final root = Directory('../features');
    expect(root.existsSync(), isTrue, reason: 'run from app/');

    final offenders = <String>[];
    for (final file in root.listSync(recursive: true).whereType<File>()) {
      final path = file.path.replaceAll('\\', '/');
      if (!path.endsWith('.dart')) continue;
      if (!path.contains('/lib/src/presentation/')) continue;
      if (path.endsWith('_strings.dart')) continue;
      final rel = path.substring(path.indexOf('features/'));
      if (_allowed.containsKey(rel)) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (_arabic.hasMatch(_code(lines[i]))) {
          offenders.add('$rel:${i + 1}: ${lines[i].trim()}');
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'Arabic in a screen means the word never follows the app language. '
          'Move it into the feature\'s string catalogue (ar + en), or add the '
          'file to _allowed with the reason its Arabic is data:\n'
          '${offenders.join('\n')}',
    );
  });
}
