import 'package:material_ui/material_ui.dart';

/// Meaning-based colors shared by every feature, so "error" or "success" is
/// one value and not a literal copied into each screen. Values are the ones
/// the screens already used, so nothing changes visually.
abstract final class SemanticColors {
  /// Errors, destructive actions, sold-out.
  static const Color danger = Color(0xFFF87171);

  /// Success, confirmed, paid.
  static const Color success = Color(0xFF34D399);

  /// A softer green used for positive amounts and badges.
  static const Color successSoft = Color(0xFF4ADE80);

  /// Warnings and pending states.
  static const Color warning = Color(0xFFFBBF24);
}
