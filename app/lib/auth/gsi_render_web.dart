import 'package:flutter/widgets.dart';
import 'package:google_sign_in_web/web_only.dart' as gsi_web;

/// Google's own button, drawn the way the page wants it: outlined, the logo on
/// the left, the text centred, and as wide as the sign-in button. Google caps
/// the width at 400px.
Widget? googleRenderedButton({double? width, String? locale}) =>
    gsi_web.renderButton(
      configuration: gsi_web.GSIButtonConfiguration(
        type: gsi_web.GSIButtonType.standard,
        theme: gsi_web.GSIButtonTheme.outline,
        size: gsi_web.GSIButtonSize.large,
        text: gsi_web.GSIButtonText.continueWith,
        shape: gsi_web.GSIButtonShape.pill,
        logoAlignment: gsi_web.GSIButtonLogoAlignment.left,
        minimumWidth: width,
        locale: locale,
      ),
    );
