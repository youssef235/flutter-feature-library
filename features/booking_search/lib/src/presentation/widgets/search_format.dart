import '../../booking_search_strings.dart';

/// ٨٠٠ م under a km, else ١٫٤ كم — in the app's own language.
String distanceLabel(int meters, {BookingSearchStrings? strings}) =>
    (strings ?? BookingSearchStrings.forAppLanguage).distance(meters);

/// «★ ٤٫٨» / «★ 4.8», in the app's own language.
String ratingLabel(double r, {BookingSearchStrings? strings}) =>
    (strings ?? BookingSearchStrings.forAppLanguage).rating(r);
