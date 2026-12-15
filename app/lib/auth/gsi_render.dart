import 'package:flutter/widgets.dart';

import 'gsi_render_stub.dart'
    if (dart.library.js_interop) 'gsi_render_web.dart'
    as impl;

/// Google's own rendered button, or null where Google does not render one.
///
/// The web module is the only place that imports `google_sign_in_web`, so the
/// pages and their tests stay readable off the browser.
Widget? googleRenderedButton({double? width, String? locale}) =>
    impl.googleRenderedButton(width: width, locale: locale);
