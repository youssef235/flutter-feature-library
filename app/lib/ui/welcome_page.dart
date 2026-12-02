import 'package:material_ui/material_ui.dart';

/// Public landing page of the platform (route `/welcome`). Light, warm paper
/// with hard ink borders and offset shadows. The numbers and plans below are
/// sample copy for the design, not real data.
abstract final class _W {
  static const Color bg = Color(0xFFF9F5F2);
  static const Color ink = Color(0xFF282825);
  static const Color body = Color(0xFF52514E);
  static const Color accent = Color(0xFFF7CB45);
  static const Color teal = Color(0xFF22A094);
}

BoxDecoration _box({
  Color color = Colors.white,
  double r = 14,
  double off = 4,
}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(r),
  border: Border.all(color: _W.ink, width: 2),
  boxShadow: [BoxShadow(color: _W.ink, offset: Offset(-off, off))],
);

class _Btn extends StatelessWidget {
  const _Btn(
    this.label, {
    required this.onTap,
    this.primary = false,
    super.key,
  });
  final String label;
  final VoidCallback? onTap;
  final bool primary;
  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        decoration: _box(
          color: primary ? _W.accent : Colors.white,
          r: 10,
          off: 3,
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: _W.ink,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
      ),
    ),
  );
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.onStart});

  /// Opens the sign-in of the platform.
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pad = wide ? 72.0 : 20.0;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Theme(
        data: ThemeData(
          useMaterial3: true,
          fontFamily: 'NotoSansArabic',
          scaffoldBackgroundColor: _W.bg,
          colorScheme: const ColorScheme.light(primary: _W.teal),
        ),
        child: Scaffold(
          backgroundColor: _W.bg,
          body: ListView(
            children: [
              _nav(pad, wide),
              Padding(
                padding: EdgeInsets.fromLTRB(pad, 40, pad, 60),
                child: _hero(wide),
              ),
              _features(pad, wide),
              Padding(
                padding: EdgeInsets.fromLTRB(pad, 50, pad, 20),
                child: _steps(wide),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(pad, 20, pad, 40),
                child: _cta(),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 28),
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

  Widget _nav(double pad, bool wide) => Container(
    padding: EdgeInsets.symmetric(horizontal: pad, vertical: 16),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: _W.ink, width: 2)),
    ),
    child: Row(
      children: [
        Container(
          width: 20,
          height: 24,
          decoration: _box(color: _W.accent, r: 6, off: 0),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            'منصة بَنّاء',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _W.ink,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        _Btn(
          'ابدأ مجانًا',
          primary: true,
          onTap: onStart,
          key: const Key('welcome.start.nav'),
        ),
      ],
    ),
  );

  Widget _hero(bool wide) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: _box(color: _W.teal, r: 7, off: 2),
          child: const Text(
            'متاح الآن',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'ابنِ تطبيق موبايل\nمن مميزات جاهزة.',
          style: TextStyle(
            color: _W.ink,
            fontSize: wide ? 52 : 34,
            fontWeight: FontWeight.w900,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'اختار المميزات اللي محتاجها، شوف التطبيق شغّال قدامك أثناء البناء، ونزّل APK وAAB وكود المصدر جاهزين.',
          style: TextStyle(color: _W.body, fontSize: 16, height: 1.9),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 14,
          runSpacing: 12,
          children: [
            _Btn(
              'ابدأ تطبيقك',
              primary: true,
              onTap: onStart,
              key: const Key('welcome.start'),
            ),
            _Btn('شوف المميزات', onTap: null),
          ],
        ),
      ],
    );
    final shot = Container(
      decoration: _box(off: 6),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          for (final r in const [
            ('قائمة الطعام', 'مفعّل'),
            ('سلة الطلبات', 'مفعّل'),
            ('الإشعارات', 'مفعّل'),
            ('نسخة الويب', 'قيد التطوير'),
          ])
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _W.ink, width: 1.5),
              ),
              child: Row(
                children: [
                  Text(
                    r.$1,
                    style: const TextStyle(
                      color: _W.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    r.$2,
                    style: TextStyle(
                      color: r.$2 == 'مفعّل' ? _W.teal : _W.body,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    if (!wide) {
      return Column(children: [text, const SizedBox(height: 28), shot]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 6, child: text),
        const SizedBox(width: 60),
        Expanded(flex: 5, child: shot),
      ],
    );
  }

  Widget _features(double pad, bool wide) {
    const items = [
      (
        'مكتبة مميزات',
        'مميزات مختبرة تركّبها بدل ما تكتبها: متجر، حجوزات، إشعارات.',
      ),
      ('معاينة حية', 'معاينة القالب في إطار موبايل ببيانات تجريبية، مش محتوى تطبيقك.'),
      ('تسليم كامل', 'APK وAAB وكود المصدر ومفتاح التوقيع في حزمة واحدة.'),
      ('هوية خاصة', 'ألوان وخطوط واسم تطبيقك في خطوة واحدة.'),
    ];
    final cards = [
      for (final i in items)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: _box(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: _box(color: _W.accent, r: 9, off: 2),
              ),
              const SizedBox(height: 12),
              Text(
                i.$1,
                style: const TextStyle(
                  color: _W.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                i.$2,
                style: const TextStyle(
                  color: _W.body,
                  fontSize: 13,
                  height: 1.8,
                ),
              ),
            ],
          ),
        ),
    ];
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: pad, vertical: 50),
      decoration: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'كل اللي تحتاجه لتطبيق جاهز للنشر',
            style: TextStyle(
              color: _W.ink,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 24),
          if (wide)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final c in cards) ...[
                    Expanded(child: c),
                    if (c != cards.last) const SizedBox(width: 18),
                  ],
                ],
              ),
            )
          else
            Column(
              children: [
                for (final c in cards)
                  Padding(padding: const EdgeInsets.only(bottom: 14), child: c),
              ],
            ),
        ],
      ),
    );
  }

  Widget _steps(bool wide) {
    const s = ['اختار قالب', 'ركّب المميزات', 'لوّن بهويتك', 'نزّل التطبيق'];
    final cards = [
      for (var i = 0; i < s.length; i++)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: _box(color: i == 3 ? _W.accent : Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '١٢٣٤'[i],
                style: const TextStyle(
                  color: _W.ink,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '٤ خطوات وتطبيقك جاهز',
          style: TextStyle(
            color: _W.ink,
            fontSize: 28,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 22),
        if (wide)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final c in cards) ...[
                  Expanded(child: c),
                  if (c != cards.last) const SizedBox(width: 18),
                ],
              ],
            ),
          )
        else
          Column(
            children: [
              for (final c in cards)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(width: double.infinity, child: c),
                ),
            ],
          ),
      ],
    );
  }

  Widget _cta() => Container(
    padding: const EdgeInsets.all(30),
    decoration: _box(color: _W.accent, r: 16, off: 6),
    child: Column(
      children: [
        const Text(
          'جاهز تبني تطبيقك الأول؟',
          style: TextStyle(
            color: _W.ink,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 16),
        _Btn(
          'ابدأ مجانًا',
          onTap: onStart,
          key: const Key('welcome.start.cta'),
        ),
      ],
    ),
  );
}
