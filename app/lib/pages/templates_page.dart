import 'dart:math' as math;

import '../apps_store.dart';
import '../template_art.dart';
import '../ui/dash/shell.dart' show dashDigits;
import '../ui/fade_image.dart';
import '../ui/pui.dart';

import 'package:material_ui/material_ui.dart';

import 'labels.dart';

/// The template carousel: the coverflow from the reference Youssef sent. One
/// card in the middle at full size, the cards either side smaller and turned
/// in depth under it, the ones beyond fading out to the edge. The card in the
/// middle is the choice.
class TemplateStep extends StatefulWidget {
  const TemplateStep({
    super.key,
    required this.selected,
    required this.onPick,
    required this.onContinue,
    this.showHeader = true,
    this.chosenLabel = 'اختيار القالب',
  });

  final AppTemplate? selected;
  final ValueChanged<AppTemplate> onPick;

  /// «متابعة إلى المكونات»: the same step forward the header asks for.
  final VoidCallback onContinue;

  /// The dashboard already draws the title, the step bar and its own next
  /// button, so the same carousel is embedded there without this step's
  /// header and summary bar.
  final bool showHeader;

  /// What the button on the chosen card says. It is the way on to the
  /// features step, so it names the choice, not the fact that it is chosen.
  final String chosenLabel;

  @override
  State<TemplateStep> createState() => _TemplateStepState();
}

class _TemplateStepState extends State<TemplateStep>
    with TickerProviderStateMixin {
  /// The cards the carousel turns through, in the order it shows them; see
  /// [AppTemplate.carousel]. The blank start is a button under the carousel,
  /// not an empty card sitting in it.
  late final List<AppTemplate> _wheel = AppTemplate.carousel;

  late int _index = () {
    final at = _wheel.indexWhere((t) => t.id == widget.selected?.id);
    // Opening on the middle of the three that build, so the step always opens
    // on something a person can pick.
    return at < 0 ? AppTemplate.openingIndex : at;
  }();

  /// Where the carousel is, in cards: 0 is the first card centred, 1.4 is a
  /// card and a half to the left. The pointer moves this number directly, so
  /// the cards follow the drag with no delay; letting go snaps it.
  late double _pos = _index.toDouble();

  /// One card step in pixels, set by the last layout.
  double _step = 260;

  AnimationController? _snap;

  /// True while a trackpad pan is moving the carousel. A trackpad reports the
  /// movement of the content, not of the finger, so it needs the opposite sign
  /// to a mouse drag and must not also be read as one.
  bool _trackpad = false;

  @override
  void initState() {
    super.initState();
    // The card in the middle is the choice, so a step that opens with nothing
    // picked takes the centred one instead of leaving a carousel with no
    // answer.
    if (widget.selected == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.selected == null) widget.onPick(_wheel[_index]);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The art is decoded off the frame clock the first time it is asked for,
    // which shows as a blank card for a beat. Warm it now.
    for (final t in _wheel) {
      final art = templateArt[t.id];
      if (art != null) precacheImage(AssetImage(art), context);
    }
  }

  @override
  void dispose() {
    _snap?.dispose();
    super.dispose();
  }

  void _settle(int i) {
    if (i == _index) return;
    setState(() => _index = i);
    widget.onPick(_wheel[i]);
  }

  /// Glides to a card and settles on it. The arrows and a tap on a side card
  /// take this road; a drag moves [_pos] itself.
  void _glideTo(double target) {
    final last = (_wheel.length - 1).toDouble();
    final to = target.clamp(0.0, last);
    _snap?.dispose();
    if ((to - _pos).abs() < 0.001) {
      _settle(to.round());
      return;
    }
    final from = _pos;
    final c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 330),
    );
    _snap = c;
    final curve = CurvedAnimation(parent: c, curve: Curves.easeOutCubic);
    c.addListener(
      () => setState(() => _pos = from + (to - from) * curve.value),
    );
    c.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        _settle(to.round());
        if (identical(_snap, c)) _snap = null;
        c.dispose();
      }
    });
    c.forward();
  }

  void _dragStart(DragStartDetails _) {
    _snap?.dispose();
    _snap = null;
  }

  void _dragUpdate(DragUpdateDetails d) {
    if (_trackpad) return;
    final last = (_wheel.length - 1).toDouble();
    // The next card sits to the left in Arabic, so a drag to the left moves
    // the carousel forward.
    setState(() => _pos = (_pos - d.delta.dx / _step).clamp(0.0, last));
  }

  void _dragEnd(DragEndDetails d) {
    final v = -d.velocity.pixelsPerSecond.dx / _step;
    var target = _pos.roundToDouble();
    // A flick carries to the next card even if the drag stopped short.
    if (v.abs() > 1.2) {
      target = v > 0 ? _pos.ceilToDouble() : _pos.floorToDouble();
    }
    _glideTo(target);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // The reference is measured off an 800px-wide gallery: the centre card is
    // 32% of the width, 1.27 as tall as it is wide, the neighbours 0.63 of it.
    final cardW = math.min(width * 0.30, 340.0);
    // The card holds its art, its name, its two counts and the way-on button.
    // Scaling the height with the width alone clipped the last two on a
    // narrow screen: the chosen card showed no button at all, which is the
    // button the owner is told to press.
    final cardH = math.max(cardW * 1.26, 320.0);
    final artH = math.min(cardW * 0.62, cardH - 168);
    _step = cardW * 0.78;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final dir = rtl ? -1.0 : 1.0;
    final canPrev = _pos > 0.001;
    final canNext = _pos < _wheel.length - 1 - 0.001;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showHeader) ...[
          const Text(
            'ما التطبيق الذي تريد بناءه؟',
            style: TextStyle(
              color: Pui.ink,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'اختر القالب الذي يناسب فكرتك، وتقدر تخصصه بعدين.',
            style: TextStyle(color: Pui.muted, fontSize: 13.5),
          ),
          const SizedBox(height: 14),
        ],
        // The gap the reference leaves between the header and the cards.
        const SizedBox(height: 20),
        SizedBox(
          height: cardH,
          child: LayoutBuilder(
            builder: (context, box) {
              final centre = box.maxWidth / 2;
              final cards = <Widget>[];
              // Farthest first, so the centred card is painted last and the
              // neighbours read as sitting under it.
              final order = [for (var i = 0; i < _wheel.length; i++) i]
                ..sort((a, b) {
                  final da = (a - _pos).abs();
                  final db = (b - _pos).abs();
                  return db.compareTo(da);
                });
              for (final i in order) {
                final d = i - _pos;
                final away = d.abs();
                if (away > 2.6) continue;
                final scale = math.pow(0.63, away).toDouble();
                // Spacing shrinks with distance, the way perspective does.
                final shift =
                    dir *
                    d.sign *
                    cardW *
                    (0.78 * away -
                        0.08 * math.min(away, 2.5) * math.min(away, 2.5));
                final fade = (1 - 0.18 * away).clamp(0.0, 1.0);
                final angle = -dir * d.sign * math.min(away, 2.2) * 0.34;
                final isCentre = away < 0.5;
                cards.add(
                  Positioned(
                    left: centre - cardW / 2 + shift,
                    top: away * cardH * 0.07,
                    width: cardW,
                    height: cardH,
                    child: Opacity(
                      opacity: fade,
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.0018)
                          ..rotateY(angle)
                          ..scaleByDouble(scale, scale, 1, 1),
                        child: RepaintBoundary(
                          child: TypeCard(
                            template: _wheel[i],
                            selected: isCentre,
                            compact: !isCentre,
                            artHeight: artH,
                            onTap: () => _glideTo(i.toDouble()),
                            onChosen: () {
                              widget.onPick(_wheel[i]);
                              widget.onContinue();
                            },
                            chosenLabel: widget.chosenLabel,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }
              return Listener(
                onPointerPanZoomStart: (_) => _trackpad = true,
                onPointerPanZoomUpdate: (e) {
                  final last = (_wheel.length - 1).toDouble();
                  setState(
                    () =>
                        _pos = (_pos + e.panDelta.dx / _step).clamp(0.0, last),
                  );
                },
                onPointerPanZoomEnd: (_) {
                  _trackpad = false;
                  _glideTo(_pos.roundToDouble());
                },
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: _dragStart,
                  onHorizontalDragUpdate: _dragUpdate,
                  onHorizontalDragEnd: _dragEnd,
                  child: Stack(clipBehavior: Clip.none, children: cards),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 31),
        // The two round arrows, centred, the way the reference has them.
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _arrow(
                key: const Key('template.prev'),
                icon: Icons.arrow_back_rounded,
                label: 'القالب اللي قبله',
                onTap: canPrev
                    ? () => _glideTo(_pos.roundToDouble() - 1)
                    : null,
              ),
              const SizedBox(width: 12),
              _arrow(
                key: const Key('template.next'),
                icon: Icons.arrow_forward_rounded,
                label: 'القالب اللي بعده',
                onTap: canNext
                    ? () => _glideTo(_pos.roundToDouble() + 1)
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            '${dashDigits('${_index + 1}')} من ${dashDigits('${_wheel.length}')}',
            key: const Key('template.counter'),
            style: const TextStyle(
              color: Pui.muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 6),
        TextButton(
          key: const Key('template.blank'),
          onPressed: () => widget.onPick(AppTemplate.blank),
          child: const Text('ابدأ من الصفر'),
        ),
        if (widget.showHeader) ...[const SizedBox(height: 10), _summary(width)],
      ],
    );
  }

  /// A round arrow under the carousel: a light ring with an arrow in it, dim
  /// at the ends of the list where there is nowhere to go.
  ///
  /// Measured live on «تطبيق جديد»: the two arrows reached the tree as bare
  /// «button» nodes with nothing to say, so a reader could not tell which way
  /// each one moves the carousel.
  Widget _arrow({
    required Key key,
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
  }) => Semantics(
    button: true,
    container: true,
    label: label,
    enabled: onTap != null,
    onTap: onTap,
    excludeSemantics: true,
    child: GestureDetector(
      key: key,
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Pui.surface,
          shape: BoxShape.circle,
          border: Border.all(color: onTap == null ? Pui.surface2 : Pui.line),
        ),
        child: Icon(
          icon,
          size: 17,
          color: onTap == null ? Pui.muted.withValues(alpha: .35) : Pui.ink,
        ),
      ),
    ),
  );

  /// The bar under the carousel: what is picked, and the one way forward.
  Widget _summary(double width) {
    final picked = widget.selected;
    final line = Text(
      picked == null
          ? 'اختار قالب عشان تكمّل'
          : 'القالب المحدد: ${picked.title} — '
                '${dashDigits('${picked.components.length}')} مكونات ستُضاف تلقائيًا',
      key: const Key('template.summary'),
      style: const TextStyle(color: Pui.muted, fontSize: 12.5),
    );
    final button = GestureDetector(
      key: const Key('template.continue'),
      onTap: picked == null ? null : widget.onContinue,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 26),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: picked == null ? Pui.surface2 : Pui.accent,
          borderRadius: BorderRadius.circular(16),
          boxShadow: picked == null
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x402F6BFF),
                    blurRadius: 22,
                    offset: Offset(0, 10),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'متابعة إلى المكونات',
              style: TextStyle(
                color: picked == null ? Pui.muted : const Color(0xFFFFFFFF),
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.1,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_back_rounded,
              size: 19,
              color: picked == null ? Pui.muted : const Color(0xFFFFFFFF),
            ),
          ],
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Pui.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Pui.line),
      ),
      child: width >= 720
          ? Row(
              children: [
                Expanded(child: line),
                const SizedBox(width: 12),
                button,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [line, const SizedBox(height: 10), button],
            ),
    );
  }
}

/// One template card. The centred one carries everything; a neighbour carries
/// the art and its name, a shade darker, the way the reference has them.
class TypeCard extends StatelessWidget {
  const TypeCard({
    super.key,
    required this.template,
    required this.selected,
    required this.onTap,
    required this.artHeight,
    this.compact = false,
    this.onChosen,
    this.chosenLabel = 'اختيار القالب',
  });

  final AppTemplate template;
  final bool selected;
  final VoidCallback onTap;
  final double artHeight;
  final bool compact;

  /// What the chosen card's «اختيار القالب» button does: it is the way on to
  /// the features screen, not just a label saying what is picked.
  final VoidCallback? onChosen;

  /// Label of that button on the chosen card.
  final String chosenLabel;

  Widget _stat(IconData icon, String text) => Expanded(
    child: Column(
      children: [
        Icon(icon, size: 20, color: Pui.muted),
        const SizedBox(height: 4),
        Text(
          text,
          style: const TextStyle(
            color: Pui.ink,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final path = templateArt[template.id];
    final art = ClipPath(
      clipper: const _WaveClipper(),
      child: path != null
          ? FadeImage(
              path,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            )
          : _ArtFallback(template: template),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Pui.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Pui.line),
          boxShadow: [
            BoxShadow(
              color: Pui.ink.withValues(alpha: .06),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(child: art),
                        if (!template.available)
                          const Positioned(top: 8, left: 8, child: _SoonChip()),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    child: Text(
                      template.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: const TextStyle(
                        color: Pui.ink,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: artHeight,
                    child: Stack(
                      children: [
                        Positioned.fill(child: art),
                        if (!template.available)
                          const Positioned(
                            top: 12,
                            left: 12,
                            child: _SoonChip(),
                          )
                        else
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Container(
                              width: 26,
                              height: 26,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: Pui.accent,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: Color(0xFFFFFFFF),
                              ),
                            ),
                          ),
                        if (template.id == 'store')
                          const Positioned(
                            top: 12,
                            right: 12,
                            child: _ArtChip(text: 'جديد'),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        // The wheel draws its side cards small. The full card
                        // does not fit in that height, and squeezing it in is
                        // what overflowed: the small card keeps its name only.
                        if (box.maxHeight < 200) {
                          return Center(
                            child: Text(
                              template.title,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Pui.ink,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          );
                        }
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                          child: Column(
                            children: [
                              Text(
                                template.title,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Pui.ink,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                template.blurb,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Pui.muted,
                                  fontSize: 12.5,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  _stat(
                                    Icons.settings_outlined,
                                    template.serverFeatureCount == null
                                        ? '${dashDigits('${template.components.length}')} مكونات'
                                        : '${dashDigits('${template.serverFeatureCount}')} ميزة',
                                  ),
                                  Container(
                                    width: 1,
                                    height: 32,
                                    color: Pui.line,
                                  ),
                                  _stat(
                                    Icons.grid_view_rounded,
                                    screensLabel(template.screens),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              if (template.available)
                                GestureDetector(
                                  key: Key('template.pick.${template.id}'),
                                  // On the chosen card this is the way on: the
                                  // owner who just picked a template presses it
                                  // and lands on the features screen.
                                  onTap: selected ? onChosen : null,
                                  child: Container(
                                    height: 42,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? Pui.accent
                                          : Pui.accentSoft,
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Text(
                                      selected ? chosenLabel : 'اختر القالب',
                                      style: TextStyle(
                                        color: selected
                                            ? const Color(0xFFFFFFFF)
                                            : Pui.accent,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  height: 42,
                                  alignment: Alignment.center,
                                  child: const Text(
                                    'قريبًا',
                                    style: TextStyle(
                                      color: Pui.muted,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// A small label that sits on the art, the way a pricing card marks its plan.
class _ArtChip extends StatelessWidget {
  const _ArtChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Pui.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Pui.line),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Pui.ink,
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: .4,
        ),
      ),
    );
  }
}

/// Curves the bottom edge of a template's art the way a pricing card bends:
/// the picture keeps the top of the card and the text sits on the wave.
class _WaveClipper extends CustomClipper<Path> {
  const _WaveClipper();

  @override
  Path getClip(Size size) {
    final w = size.width;
    final y = size.height - 26;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, y)
      ..quadraticBezierTo(w * 0.75, y + 26, w * 0.5, y)
      ..quadraticBezierTo(w * 0.25, y - 26, 0, y)
      ..close();
  }

  @override
  bool shouldReclip(_WaveClipper oldClipper) => false;
}

/// The soft gradient a type without a picture draws: its own colour washed
/// out, its icon in the middle. Deliberate, not an empty square.
class _ArtFallback extends StatelessWidget {
  const _ArtFallback({required this.template});

  final AppTemplate template;

  @override
  Widget build(BuildContext context) {
    final c = Color(template.colorValue);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            Color.alphaBlend(c.withValues(alpha: .22), Pui.surface),
            Color.alphaBlend(c.withValues(alpha: .07), Pui.surface),
          ],
        ),
      ),
      child: Center(
        child: Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Pui.surface.withValues(alpha: .92),
            shape: BoxShape.circle,
            border: Border.all(color: c.withValues(alpha: .22)),
          ),
          child: Icon(
            templateGlyph[template.id] ?? Icons.widgets_outlined,
            size: 30,
            color: c,
          ),
        ),
      ),
    );
  }
}

/// «قريبًا»: the type is on the map, the platform does not build it yet.
class _SoonChip extends StatelessWidget {
  const _SoonChip();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: Pui.ink.withValues(alpha: .82),
      borderRadius: BorderRadius.circular(999),
    ),
    child: const Text(
      'قريبًا',
      style: TextStyle(
        color: Color(0xFFFFFFFF),
        fontSize: 11,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}
