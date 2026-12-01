// DESIGN-LAYER
// The theme of a generated app, built from the design tokens.
import 'package:app_core/app_core.dart' show Midnight;
import 'package:material_ui/material_ui.dart' show ThemeData;

import '../tokens/design_tokens.dart';

/// Light and dark theme of the generated app (both are the Midnight tokens).
ThemeData designTheme() => Midnight.theme(designTint);
