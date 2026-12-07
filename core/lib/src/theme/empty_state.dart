import 'package:material_ui/material_ui.dart';

import 'midnight.dart';

/// Shown where a list has nothing to show yet: an icon and a short line,
/// instead of a blank area.
///
/// Give it [title], [hint] and an [onAction] and it becomes a proper empty
/// screen: a soft badge, a bold line, what to do next, and a way there. A bare
/// line of text reads like a broken screen.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.title,
    this.hint,
    this.actionLabel,
    this.onAction,
    this.tint,
    this.badge = false,
    this.keyName,
    super.key,
  });

  final String message;
  final IconData icon;

  /// A bold line above [message]. Falls back to [message] alone.
  final String? title;

  /// What to do next, under the title.
  final String? hint;

  /// With [onAction], a button at the bottom.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// The accent of the badge and the button.
  final MidnightTint? tint;

  /// A soft circle behind the icon. On by default once there is a title.
  final bool badge;

  /// Prefix for the keys of this view's parts, so a screen's test can find
  /// them: `<keyName>.title`, `.hint`, `.action`.
  final String? keyName;

  bool get _big => title != null;

  @override
  Widget build(BuildContext context) {
    final color = (tint ?? MidnightTint.violet).acc;
    final key = keyName;
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_big && badge)
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(border: Border.all(color: Midnight.line)),
            child: Icon(icon, size: 34, color: Midnight.ink),
          )
        else
          Icon(icon, size: _big ? 40 : 40, color: _big ? color : Midnight.muted),
        SizedBox(height: _big ? 18 : 10),
        if (_big) ...[
          Text(
            title!,
            key: key == null ? null : Key('$key.title'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Midnight.ink,
            ),
          ),
          const SizedBox(height: 8),
        ],
        Text(
          message,
          key: key == null ? null : Key('$key.message'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _big ? Midnight.muted : Midnight.muted,
            fontSize: _big ? 12.5 : 14,
            height: _big ? 1.7 : 1.5,
          ),
        ),
        if (hint != null) ...[
          const SizedBox(height: 6),
          Text(
            hint!,
            key: key == null ? null : Key('$key.hint'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, height: 1.7, color: Midnight.muted),
          ),
        ],
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: 22),
          SizedBox(
            width: 240,
            height: 48,
            child: Material(
              color: Midnight.accent,
              child: InkWell(
                key: key == null ? null : Key('$key.action'),
                onTap: onAction,
                child: Center(
                  child: Text(
                    actionLabel!,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Midnight.bg,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: _big ? 28 : 32,
          vertical: _big ? 24 : 28,
        ),
        child: body,
      ),
    );
  }
}
