import 'package:material_ui/material_ui.dart';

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
  /// Below this the card disappears into the page, so the circle says so.
  static const _tooClose = 1.05;

  String? _primary;
  String? _secondary;
  String? _card;
  String? _background;
  bool _dark = false;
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
  }

  Color? _color(String? hex) =>
      hex == null ? null : Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));

  /// The card and the page as they will look, defaults included.
  bool get _cardFadesIntoPage {
    final card = _color(_card) ?? (_dark ? const Color(0xFF1A1917) : const Color(0xFFFDFBF6));
    final bg = _color(_background) ?? (_dark ? const Color(0xFF121110) : const Color(0xFFF6F2EA));
    return contrastRatio(card, bg) < _tooClose;
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _saved = false;
    });
    await widget.store.setTheme(
      widget.app.id,
      themeMode: _dark ? 'dark' : 'light',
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
            'ألوان التطبيق ومظهره. الاختيار بيوصل البيلد الجاي.',
            style: TextStyle(color: Pui.muted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _modeChip('فاتح', false, const Key('design.mode.light')),
              const SizedBox(width: 8),
              _modeChip('غامق', true, const Key('design.mode.dark')),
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
                _dark ? const Color(0xFF1A1917) : const Color(0xFFFDFBF6),
                const Key('design.card'),
                (v) => _card = v,
                warn: _cardFadesIntoPage,
              ),
              _circle(
                'الخلفية',
                _background,
                _dark ? const Color(0xFF121110) : const Color(0xFFF6F2EA),
                const Key('design.background'),
                (v) => _background = v,
              ),
            ],
          ),
          if (_cardFadesIntoPage) ...[
            const SizedBox(height: 10),
            Text(
              'لون الكارت قريب من الخلفية: الكروت مش هتفرق عن الصفحة.',
              key: const Key('design.card.warning'),
              style: TextStyle(color: Pui.danger, fontSize: 11.5),
            ),
          ],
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
    void Function(String?) apply, {
    bool warn = false,
  }) {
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
                  border: Border.all(
                    color: unset ? Pui.line : Pui.ink,
                    width: unset ? 1 : 2,
                  ),
                ),
              ),
              // A pick that cannot be read where it is used says so here,
              // rather than after the build.
              if (warn)
                PositionedDirectional(
                  end: -2,
                  top: -2,
                  child: Container(
                    key: const Key('design.card.warn-mark'),
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Pui.danger,
                      shape: BoxShape.circle,
                      border: Border.all(color: Pui.surface, width: 1.5),
                    ),
                    child: const Icon(
                      Icons.priority_high_rounded,
                      size: 10,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(color: Pui.muted, fontSize: 11),
          ),
          Text(
            unset ? 'افتراضي' : value,
            style: TextStyle(color: Pui.ink, fontSize: 10),
          ),
        ],
      ),
    );
  }

  /// A small live look: the page in the chosen background, a card in the
  /// chosen card colour on it, and the accent bar. The two surfaces meet at a
  /// hairline, so the owner sees the gap between them before the build.
  Widget _preview() {
    final bg =
        _color(_background) ??
        (_dark ? const Color(0xFF121110) : const Color(0xFFF6F2EA));
    final card =
        _color(_card) ??
        (_dark ? const Color(0xFF1A1917) : const Color(0xFFFDFBF6));
    final accent = _color(_primary) ?? const Color(0xFF8C3B23);
    final ink = _dark ? const Color(0xFFF4EFE4) : const Color(0xFF17150F);
    return Container(
      key: const Key('design.preview'),
      height: 96,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        // The page, not a panel: this is the colour the owner picked for the
        // background, so a card that fades into it shows right here.
        color: bg,
        border: Border.all(color: Pui.line),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: card,
              border: Border.all(color: Pui.line),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(height: 8, width: 100, color: accent),
                const SizedBox(height: 8),
                Container(
                  height: 6,
                  width: 140,
                  color: ink.withValues(alpha: 0.55),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 6,
                  width: 80,
                  color: ink.withValues(alpha: 0.25),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
