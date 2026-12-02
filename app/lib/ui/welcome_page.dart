import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Public landing page of the platform (route `/welcome`). Blue sky hero,
/// lime and navy buttons, bento cards (Aeline direction). Only two numbers
/// are real: 30 ready features and 4 templates. The logo strip holds labelled
/// examples, not customers, and the preview cards are design illustrations.
abstract final class _W {
  static const Color sky = Color(0xFF1E88E5);
  static const Color skyDeep = Color(0xFF0B5FD0);
  static const Color navy = Color(0xFF0B2A5B);
  static const Color lime = Color(0xFFD7F75B);
  static const Color ink = Color(0xFF111418);
  static const Color body = Color(0xFF5B6270);
  static const Color soft = Color(0xFFF1F2F4);
  static const Color pale = Color(0xFFBFD9FF);
  static const String font = 'Cairo';
}

class _Pill extends StatelessWidget {
  const _Pill(
    this.label, {
    required this.onTap,
    required this.bg,
    required this.fg,
    this.arrow = false,
    super.key,
  });
  final String label;
  final VoidCallback? onTap;
  final Color bg;
  final Color fg;
  final bool arrow;
  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.fromLTRB(arrow ? 8 : 20, 8, 20, 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(40),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (arrow) ...[
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: _W.ink,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_outward_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
            ],
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SkyPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_W.skyDeep, _W.sky, Color(0xFF5BB4F5)],
        ).createShader(Offset.zero & s),
    );
    final cloud = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);
    final r = math.Random(7);
    for (var i = 0; i < 14; i++) {
      final x = r.nextDouble() * s.width;
      final y = s.height * (0.55 + r.nextDouble() * 0.45);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: 120 + r.nextDouble() * 220,
          height: 40 + r.nextDouble() * 60,
        ),
        cloud,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.onStart});

  /// Opens the sign-in of the platform.
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pad = wide ? 56.0 : 16.0;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Theme(
        data: ThemeData(
          useMaterial3: true,
          fontFamily: _W.font,
          scaffoldBackgroundColor: Colors.white,
          colorScheme: const ColorScheme.light(primary: _W.sky),
        ),
        child: Scaffold(
          backgroundColor: Colors.white,
          body: ListView(
            padding: EdgeInsets.fromLTRB(pad / 2, 10, pad / 2, 0),
            children: [
              _hero(wide),
              _logos(),
              _about(pad, wide),
              _bento(pad, wide),
              _steps(pad, wide),
              _cta(pad),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Text(
                    '© منصة بَنّاء ٢٠٢٦',
                    style: TextStyle(color: _W.body, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hero(bool wide) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: CustomPaint(
      painter: _SkyPainter(),
      child: Padding(
        padding: EdgeInsets.fromLTRB(wide ? 40 : 16, 16, wide ? 40 : 16, 36),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: wide ? 1000 : 420,
                child: Row(
                  children: [
                    _Pill(
                      'ابدأ مجانًا',
                      bg: _W.lime,
                      fg: _W.ink,
                      onTap: onStart,
                      key: const Key('welcome.start.nav'),
                    ),
                    const Spacer(),
                    const Text(
                      'منصة بَنّاء',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.layers_rounded, color: Colors.white),
                  ],
                ),
              ),
            ),
            SizedBox(height: wide ? 70 : 44),
            Text(
              'ابنِ تطبيق موبايل\nمن مميزات جاهزة.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: wide ? 60 : 36,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'اختار المميزات اللي محتاجها، شوف التطبيق قدامك ببيانات تجريبية، ونزّله جاهز.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _W.pale, fontSize: 15, height: 1.8),
            ),
            const SizedBox(height: 22),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                _Pill(
                  'ابدأ تطبيقك',
                  arrow: true,
                  bg: _W.lime,
                  fg: _W.ink,
                  onTap: onStart,
                  key: const Key('welcome.start'),
                ),
                const _Pill(
                  'شوف المميزات',
                  bg: _W.navy,
                  fg: Colors.white,
                  onTap: null,
                ),
              ],
            ),
            SizedBox(height: wide ? 60 : 36),
            _cards(wide),
            const SizedBox(height: 14),
            const Text(
              'رسوم توضيحية للتصميم، مش لقطات من تطبيقات عملاء',
              style: TextStyle(color: _W.pale, fontSize: 11),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _mini(Widget child, {double w = 120, double h = 150, Color? bg}) =>
      Container(
        width: w,
        height: h,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bg ?? Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Color(0x33000000), blurRadius: 18),
          ],
        ),
        child: child,
      );

  Widget _bar(double w, {Color c = _W.soft}) => Container(
    width: w,
    height: 8,
    margin: const EdgeInsets.only(bottom: 7),
    decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(4)),
  );

  Widget _cards(bool wide) {
    final list = <Widget>[
      _mini(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _bar(50, c: _W.sky),
            _bar(80),
            _bar(70),
            _bar(90),
          ],
        ),
      ),
      _mini(
        const Center(
          child: Text(
            'متجر',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
        ),
        bg: _W.lime,
      ),
      _mini(
        const Center(
          child: Text(
            'حجوزات',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
        ),
        bg: _W.ink,
      ),
      _mini(
        const Center(
          child: Text(
            'مطعم',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
        ),
      ),
      _mini(
        const Center(
          child: Icon(Icons.add_rounded, color: Colors.white, size: 34),
        ),
        bg: Colors.white.withValues(alpha: 0.28),
      ),
    ];
    final shown = wide ? list : list.take(3).toList();
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < shown.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Transform.rotate(
                angle: (i - (shown.length - 1) / 2) * 0.05,
                child: shown[i],
              ),
            ),
        ],
      ),
    );
  }

  Widget _logos() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 26),
    child: Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 28,
          runSpacing: 10,
          children: [
            for (var i = 1; i <= 5; i++)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.hexagon_outlined, color: Color(0xFFB0B5BF)),
                  const SizedBox(width: 6),
                  Text(
                    'شعار مثال $i',
                    style: const TextStyle(
                      color: Color(0xFFB0B5BF),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'أمثلة للتصميم فقط، مش عملاء حقيقيين',
          style: TextStyle(color: _W.body, fontSize: 11),
        ),
      ],
    ),
  );

  Widget _about(double pad, bool wide) => Padding(
    padding: EdgeInsets.fromLTRB(pad, 20, pad, 30),
    child: Column(
      children: [
        const Text(
          '• عن المنصة',
          style: TextStyle(
            color: _W.ink,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'منصة بتجمّع مميزات مختبرة\nفي تطبيق واحد يخصّك',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _W.ink,
            fontSize: wide ? 40 : 26,
            fontWeight: FontWeight.w800,
            height: 1.4,
          ),
        ),
      ],
    ),
  );

  Widget _stat(String big, String small, Color bg, Color fg) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          big,
          style: TextStyle(
            color: fg,
            fontSize: 44,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(small, style: TextStyle(color: fg, fontSize: 13, height: 1.7)),
      ],
    ),
  );

  Widget _bento(double pad, bool wide) {
    final a = _stat(
      '٣٠',
      'ميزة جاهزة ومختبرة: متجر، حجوزات، مطعم، إشعارات وغيرها.',
      _W.sky,
      Colors.white,
    );
    final b = _stat(
      '٤',
      'قوالب تبدأ منها: فاضي، متجر، مطعم، حجوزات.',
      _W.soft,
      _W.ink,
    );
    final c = _stat(
      'APK + كود',
      'تسليم كامل: التطبيق وكود المصدر.',
      _W.lime,
      _W.ink,
    );
    final d = _stat(
      'معاينة حية',
      'ببيانات تجريبية قبل ما تنزّل.',
      _W.ink,
      Colors.white,
    );
    if (!wide) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: pad),
        child: Column(
          children: [
            for (final w in [a, b, c, d])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(width: double.infinity, child: w),
              ),
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: pad),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 4, child: a),
            const SizedBox(width: 14),
            Expanded(flex: 4, child: b),
            const SizedBox(width: 14),
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: c),
                  const SizedBox(height: 14),
                  Expanded(child: d),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _steps(double pad, bool wide) {
    const s = ['اختار قالب', 'ركّب المميزات', 'لوّن بهويتك', 'نزّل التطبيق'];
    final cards = [
      for (var i = 0; i < s.length; i++)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: i == 3 ? _W.lime : _W.soft,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '١٢٣٤'[i],
                style: const TextStyle(
                  color: _W.ink,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                s[i],
                style: const TextStyle(
                  color: _W.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(pad, 50, pad, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '٤ خطوات وتطبيقك جاهز',
            style: TextStyle(
              color: _W.ink,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          if (wide)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final c in cards) ...[
                    Expanded(child: c),
                    if (c != cards.last) const SizedBox(width: 14),
                  ],
                ],
              ),
            )
          else
            Column(
              children: [
                for (final c in cards)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SizedBox(width: double.infinity, child: c),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cta(double pad) => Padding(
    padding: EdgeInsets.fromLTRB(pad, 20, pad, 10),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: CustomPaint(
        painter: _SkyPainter(),
        child: Padding(
          padding: const EdgeInsets.all(34),
          child: Center(
            child: Column(
              children: [
                const Text(
                  'جاهز تبني تطبيقك الأول؟',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                _Pill(
                  'ابدأ مجانًا',
                  arrow: true,
                  bg: _W.lime,
                  fg: _W.ink,
                  onTap: onStart,
                  key: const Key('welcome.start.cta'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
