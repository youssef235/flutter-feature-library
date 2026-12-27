import 'package:material_ui/material_ui.dart';
import 'package:app_core/app_core.dart';

import '../platform_flags.dart';

import '../apps_store.dart';
import '../ui/pui.dart';
import 'wizard/custom_color_dialog.dart';

/// The app's look, editable after it exists: one circle per colour — accent,
/// second colour, card, page background — plus light or dark. A tap opens the
/// same colour picker the wizard uses. Every pick saves on the spot, so the
/// build that follows reads it from the app's settings, the same keys the
/// wizard writes and the preview reads.
class DesignSection extends StatefulWidget {
  const DesignSection({super.key, required this.store, required this.app});

  final AppsStore store;
  final AppProject app;

  @override
  State<DesignSection> createState() => _DesignSectionState();
}

class _DesignSectionState extends State<DesignSection> {
  String? _primary;
  String? _secondary;
  String? _card;
  String? _background;
  bool _dark = false;
  String _font = '';
  String _radius = '';
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void didUpdateWidget(covariant DesignSection old) {
    super.didUpdateWidget(old);
    if (old.app.id != widget.app.id) _read();
  }

  void _read() {
    String? hex(String key) {
      final v = widget.app.settings[key];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    _primary = hex('primaryColor');
    _secondary = hex('secondaryColor');
    _card = hex('cardColor');
    _background = hex('backgroundColor');
    _dark = widget.app.settings['themeMode'] == 'dark';
    final font = widget.app.settings['fontFamily'];
    _font = font is String ? font : '';
    final radius = widget.app.settings['radiusScale'];
    _radius = radius is String ? radius : '';
  }

  Color? _color(String? hex) =>
      hex == null ? null : Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _saved = false;
    });
    await widget.store.setTheme(
      widget.app.id,
      themeMode: _dark ? 'dark' : 'light',
      fontFamily: _font,
      radiusScale: _radius,
      primaryColor: _primary,
      secondaryColor: _secondary,
      cardColor: _card,
      backgroundColor: _background,
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saved = true;
    });
  }

  Future<void> _pick(String? current, void Function(String?) apply) async {
    final picked = await showCustomColorDialog(context, initial: current);
    if (picked == null) return;
    setState(() => apply('#$picked'));
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    return PuiCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'التصميم',
                  style: TextStyle(
                    color: Pui.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (_saving)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (_saved)
                Text(
                  'اتحفظ',
                  key: const Key('design.saved'),
                  style: TextStyle(color: Pui.muted, fontSize: 11.5),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'ألوان التطبيق ومظهره. الاختيار بيوصل للبناء الجاي.',
            style: TextStyle(color: Pui.muted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _modeChip('فاتح', false, const Key('design.mode.light')),
              // Dark mode is hidden (platform_flags.dart), so no second chip.
              if (darkModeEnabled) ...[
                const SizedBox(width: 8),
                _modeChip('غامق', true, const Key('design.mode.dark')),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'الخط',
            style: TextStyle(color: Pui.ink, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in _fonts) _fontChip(f.$1, f.$2, f.$3),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'استدارة الزوايا',
            style: TextStyle(color: Pui.ink, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in _radii) _radiusChip(r.$1, r.$2),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 22,
            runSpacing: 14,
            children: [
              _circle(
                'الأكسنت',
                _primary,
                const Color(0xFF8C3B23),
                const Key('design.primary'),
                (v) => _primary = v,
              ),
              _circle(
                'الثانوي',
                _secondary,
                const Color(0xFFD3775A),
                const Key('design.secondary'),
                (v) => _secondary = v,
              ),
              _circle(
                'الكارت',
                _card,
                const Color(0xFFE5E7EB),
                const Key('design.card'),
                (v) => _card = v,
              ),
              _circle(
                'الخلفية',
                _background,
                const Color(0xFFF3F4F6),
                const Key('design.background'),
                (v) => _background = v,
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Two discs used to fall back to the dark template colours, so four
          // different choices read as four blue circles with no words.
          Text(
            'البطاقة والخلفية على الافتراضي (لون القالب) بعد. اضغط على أي دائرة '
            'تختار لون، والاختيار بيتحفظ على التطبيق.',
            key: const Key('design.colors.hint'),
            style: TextStyle(color: Pui.muted, fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 14),
          _preview(),
        ],
      ),
    );
  }

  Widget _modeChip(String label, bool dark, Key key) {
    final on = _dark == dark;
    return InkWell(
      key: key,
      onTap: () async {
        setState(() => _dark = dark);
        await _save();
      },
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: on ? Pui.accentSoft : Pui.surface2,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: on ? Pui.primary : Pui.line),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: on ? Pui.primary : Pui.ink,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _circle(
    String label,
    String? value,
    Color fallback,
    Key key,
    void Function(String?) apply,
  ) {
    final color = _color(value) ?? fallback;
    final unset = value == null;
    return InkWell(
      key: key,
      onTap: () => _pick(value, apply),
      customBorder: const CircleBorder(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  // A hairline: a picked colour has to read as itself, not as
                  // a disc inside a heavy ring.
                  border: Border.all(color: Pui.line),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(color: Pui.muted, fontSize: 11),
          ),
          if (unset)
            Text(
              'افتراضي',
              style: TextStyle(color: Pui.ink, fontSize: 11),
            )
          else
            // A hex is a value, not Arabic prose: an isolate keeps the # and
            // the digits in order inside a right-to-left line.
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                value,
                style: TextStyle(color: Pui.ink, fontSize: 11),
              ),
            ),
        ],
      ),
    );
  }

  /// The families the generated app can be built with. All four ship inside
  /// the bundle, so a pick never needs a new asset.
  static const List<(String, String, String)> _fonts = [
    ('plex', 'IBM Plex Sans Arabic', 'IBMPlexSansArabic'),
    ('alexandria', 'Alexandria', 'Alexandria'),
    ('cairo', 'Cairo', 'Cairo'),
    ('noto', 'Noto Sans Arabic', 'NotoSansArabic'),
  ];

  /// Corner choices, as the scale the generated app multiplies its radii by.
  static const List<(String, String)> _radii = [
    ('0.6', 'حاد'),
    ('1', 'عادي'),
    ('1.6', 'دائري'),
  ];

  String get _fontFamily {
    final id = _font.isEmpty ? 'plex' : _font;
    for (final f in _fonts) {
      if (f.$1 == id) return f.$3;
    }
    return 'IBMPlexSansArabic';
  }

  double get _radiusValue => double.tryParse(_radius) ?? 1;

  /// One font the owner can pick, drawn in the family it offers so the choice
  /// is read before it is made.
  Widget _fontChip(String id, String label, String family) {
    final chosen = (_font.isEmpty && id == 'plex') || _font == id;
    return InkWell(
      key: Key('design.font.$id'),
      onTap: () async {
        if (chosen) return;
        setState(() => _font = id);
        await _save();
      },
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: chosen ? Pui.surface2 : Pui.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: chosen ? Pui.accent : Pui.line),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: family,
            color: chosen ? Pui.accent : Pui.ink,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  /// One corner choice, drawn as a square with that corner.
  Widget _radiusChip(String value, String label) {
    final chosen = (_radius.isEmpty && value == '1') || _radius == value;
    final r = (double.tryParse(value) ?? 1) * 14;
    return InkWell(
      key: Key('design.radius.$value'),
      onTap: () async {
        if (chosen) return;
        setState(() => _radius = value);
        await _save();
      },
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: chosen ? Pui.surface2 : Pui.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: chosen ? Pui.accent : Pui.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: chosen ? Pui.accent : Pui.muted,
                borderRadius: BorderRadius.circular(r),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: chosen ? Pui.accent : Pui.ink,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A real small look: the store's own header built with the colours, the
  /// font and the corner radius picked here — name, search field and one
  /// product tile. Not grey bars: what the owner sees is what the build gets.
  Widget _preview() {
    final bg = _color(_background) ?? Midnight.bg;
    final card = _color(_card) ?? Midnight.glass;
    final accent = _color(_primary) ?? Midnight.accent;
    final ink = Midnight.ink;
    final radius = _radiusValue;
    return Container(
      key: const Key('design.preview'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        // The page, not a panel: this is the colour the owner picked for the
        // background, so a card that fades into it shows right here.
        color: bg,
        border: Border.all(color: Pui.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(8 * radius),
                ),
                child: Text(
                  'م',
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    color: const Color(0xFFFFFFFF),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'متجرك',
                style: TextStyle(
                  fontFamily: _fontFamily,
                  color: ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.shopping_bag_outlined,
                size: 16,
                color: ink.withValues(alpha: 0.7),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(10 * radius),
              border: Border.all(color: Pui.line),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search,
                  size: 15,
                  color: ink.withValues(alpha: 0.5),
                ),
                const SizedBox(width: 6),
                // The placeholder takes what is left of the field instead of
                // its natural width: on a 390 phone the row was one pixel too
                // wide and the text was clipped.
                Expanded(
                  child: Text(
                    'دور على قطعة أو ماركة',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: _fontFamily,
                      color: ink.withValues(alpha: 0.55),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(12 * radius),
              border: Border.all(color: Pui.line),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(9 * radius),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'حقيبة جلد',
                      style: TextStyle(
                        fontFamily: _fontFamily,
                        color: ink,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      AppMoney.price(1499),
                      style: TextStyle(
                        fontFamily: _fontFamily,
                        color: accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
