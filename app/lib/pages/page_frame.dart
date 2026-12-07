import 'package:app_core/app_core.dart';

import '../ui/pui.dart';

import 'package:material_ui/material_ui.dart';

MidnightTint get _tint => MidnightTint.platform;

/// Shared frame of the inner pages: brand, back link, title, body.
class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.bottom,
  });

  /// A bar pinned under the scrolling content (the wizard's next button).
  final Widget? bottom;

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PuiScaffold(
        tint: _tint,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: puiGutter(context, bottom: 40),
                children: [
                  Row(
                    children: [
                      const PuiBrand(),
                      const Spacer(),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          final nav = Navigator.of(context);
                          // An app link can be the only page: go to the apps.
                          if (nav.canPop()) {
                            nav.pop();
                          } else {
                            nav.pushReplacementNamed('/apps');
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const PuiChevron(size: 13),
                              const SizedBox(width: 6),
                              Text(
                                'رجوع',
                                style: TextStyle(
                                  color: Pui.muted,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    title,
                    style: TextStyle(
                      color: Pui.ink,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: TextStyle(color: Pui.muted, fontSize: 13),
                    ),
                  ],
                  const SizedBox(height: 20),
                  ...children,
                ],
              ),
            ),
            ?bottom,
          ],
        ),
      ),
    );
  }
}

/// Children laid out in 1 column on a phone, 2 on a tablet and 3 on a wide
/// desktop page. Each child gets the same width.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.compact = false,
  });
  final List<Widget> children;

  /// Small cards (the component picker): up to 4 per row.
  final bool compact;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      // One card per row on a phone: two 160px cards put every line of the
      // Arabic title on its own row.
      var cols = compact
          ? (c.maxWidth >= 680
                ? 4
                : c.maxWidth >= 520
                ? 3
                : c.maxWidth >= 380
                ? 2
                : 1)
          : (c.maxWidth >= 1000
                ? 4
                : c.maxWidth >= 620
                ? 2
                : 1);
      // Never leave one card alone on the last row: drop a column when the
      // count would end with a single orphan.
      if (cols > 2 && children.length > cols && children.length % cols == 1) {
        cols -= 1;
      }
      // Rows of equal-height cells, so cards of different text length line up.
      return Column(
        children: [
          for (var i = 0; i < children.length; i += cols) ...[
            if (i > 0) const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = 0; j < cols; j++) ...[
                    if (j > 0) const SizedBox(width: 12),
                    Expanded(
                      child: i + j < children.length
                          ? children[i + j]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}

/// A form-sized column (name, review) centred on a wide page.
class Narrow extends StatelessWidget {
  const Narrow({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: child,
    ),
  );
}
