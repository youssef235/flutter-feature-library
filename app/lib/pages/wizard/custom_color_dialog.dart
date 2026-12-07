import 'package:material_ui/material_ui.dart';

import '../../ui/pui.dart';

/// A colour the owner picked himself, next to the ready themes.
///
/// The grid is a plain HSL sweep (twelve hues at three lightnesses) so there
/// is always something close at hand, and the hex field takes an exact value
/// from a brand guide. The strip under it shows the colour with light and dark
/// text and the WCAG contrast of the better one, so a colour that cannot carry
/// readable text is called out before it reaches the app.
Future<String?> showCustomColorDialog(
  BuildContext context, {
  String? initial,
}) => showDialog<String>(
  context: context,
  builder: (_) => _CustomColorDialog(initial: initial),
);

/// `#RRGGBB` or `RRGGBB` -> `RRGGBB`, anything else -> null.
String? normalizeHex(String raw) {
  final v = raw.trim().replaceFirst('#', '').toUpperCase();
  if (!RegExp(r'^[0-9A-F]{6}$').hasMatch(v)) return null;
  return v;
}

/// The twelve hues of the grid at one lightness, in the order they are drawn.
/// Sixteen colours picked to live next to the Atelier palette: clay, ink,
/// olive, dusty blue, terracotta and warm grey. The platform accent is first,
/// so the owner can always get back to it. No default Material sweep.
const List<int> _atelierSwatches = [
  0xFF8C3B23, // the platform accent
  0xFFA6563C, // rust
  0xFFD3775A, // clay
  0xFF9C6B4A, // burnt sienna
  0xFFB08A5A, // sand
  0xFFC9A227, // ochre
  0xFF6B6B3A, // olive
  0xFF55694B, // olive green
  0xFF3E5C50, // deep green
  0xFF3F5B7A, // dusty blue
  0xFF5B5B7A, // dusty indigo
  0xFF7C8CA1, // soft blue grey
  0xFF8E5A6B, // muted plum
  0xFF7A6A5A, // warm grey
  0xFF4A4437, // label ink
  0xFF17150F, // ink
];

/// WCAG contrast ratio between [a] and [b], from 1 to 21.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

class _CustomColorDialog extends StatefulWidget {
  const _CustomColorDialog({this.initial});

  final String? initial;

  @override
  State<_CustomColorDialog> createState() => _CustomColorDialogState();
}

class _CustomColorDialogState extends State<_CustomColorDialog> {
  late String _hex = normalizeHex(widget.initial ?? '') ?? '7C5CFF';
  late final TextEditingController _field = TextEditingController(text: _hex);

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  Color get _color => Color(int.parse('FF$_hex', radix: 16));

  void _pick(String hex) {
    setState(() {
      _hex = hex;
      _field.text = hex;
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    final onLight = contrastRatio(color, Colors.white);
    final onDark = contrastRatio(color, const Color(0xFF111827));
    final useWhite = onLight >= onDark;
    final best = useWhite ? onLight : onDark;
    final readable = best >= 4.5;
    return AlertDialog(
      backgroundColor: Pui.surface,
      title: Text(
        'لون مخصص',
        style: TextStyle(color: Pui.ink, fontWeight: FontWeight.w800),
      ),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'اختار لون من الشبكة أو اكتب كود اللون بالظبط.',
              style: TextStyle(color: Pui.muted, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final v in _atelierSwatches)
                  _Swatch(
                    color: Color(v),
                    chosen: false,
                    onTap: () => _pick(_toHex(Color(v))),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  'كود اللون',
                  style: TextStyle(
                    color: Pui.ink,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 130,
                  child: TextField(
                    key: const Key('custom_color_hex'),
                    controller: _field,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      isDense: true,
                      prefixText: '#',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) {
                      final hex = normalizeHex(v);
                      if (hex != null) setState(() => _hex = hex);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(color: Pui.line),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'نص على اللون ده',
                    style: TextStyle(
                      color: useWhite ? Colors.white : const Color(0xFF111827),
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    readable
                        ? 'مقروء · تباين ${best.toStringAsFixed(1)}'
                        : 'التباين ضعيف · ${best.toStringAsFixed(1)} — '
                              'النص ممكن يبقى صعب يتقري',
                    style: TextStyle(
                      color: useWhite
                          ? Colors.white.withValues(alpha: 0.9)
                          : const Color(0xFF111827).withValues(alpha: 0.9),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          key: const Key('custom_color_use'),
          onPressed: () => Navigator.of(context).pop(_hex),
          child: const Text('استخدم اللون'),
        ),
      ],
    );
  }
}

String _toHex(Color c) {
  final v = c.toARGB32() & 0xFFFFFF;
  return v.toRadixString(16).padLeft(6, '0').toUpperCase();
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.chosen,
    required this.onTap,
  });

  final Color color;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(2),
    child: Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: chosen ? Pui.ink : Pui.line),
      ),
    ),
  );
}

/// A sibling of [hex] moved [delta] in HSL lightness, for the secondary slot
/// when the owner picks one colour and expects a matching pair.
String shadeOf(String hex, double delta) {
  final normalized = normalizeHex(hex);
  if (normalized == null) return hex;
  final hsl = HSLColor.fromColor(Color(int.parse('FF$normalized', radix: 16)));
  return _toHex(
    hsl
        .withLightness((hsl.lightness + delta).clamp(0.16, 0.88))
        .withSaturation((hsl.saturation * 0.95).clamp(0.0, 1.0))
        .toColor(),
  );
}
