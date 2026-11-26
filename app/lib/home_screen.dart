import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

const MidnightTint _tint = MidnightTint.platform;

/// "تطبيقاتي" dashboard of بَنّاء, built from design/platform/09-myapps.
///
/// Host code: it reads the signed-in session from the auth feature's public
/// cubit and lists every composed feature module as a component.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.features});

  final List<FeatureModule> features;

  @override
  Widget build(BuildContext context) {
    final auth = features.whereType<AuthFeature>().firstOrNull;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pad = wide ? 48.0 : 20.0;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: MidnightScaffold(
      tint: _tint,
      child: BlocBuilder<AuthCubit, AuthState>(
        bloc: auth?.cubit,
        builder: (context, state) {
          final session = state is AuthSignedIn ? state.session : null;
          final name = (session?.displayName.isNotEmpty ?? false)
              ? session!.displayName
              : (session?.email ?? '');
          final first = name.split(' ').first;
          return ListView(
            padding: EdgeInsets.fromLTRB(pad, 18, pad, 32),
            children: [
              _NavBar(name: name, wide: wide, onSignOut: auth?.cubit.signOut),
              const SizedBox(height: 28),
              _PageHead(first: first, wide: wide),
              const SizedBox(height: 20),
              _Stats(wide: wide),
              const SizedBox(height: 22),
              _AppsGrid(wide: wide),
              const SizedBox(height: 20),
              const _Activity(),
            ],
          );
        },
      ),
    ));
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.name, required this.wide, this.onSignOut});

  final String name;
  final bool wide;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? 'ب' : name.characters.first;
    return Row(
      children: [
        const PlatformBrand(),
        if (wide) ...[
          const Spacer(),
          const _NavLink('تطبيقاتي', active: true),
          const _NavLink('القوالب'),
          const _NavLink('المكوّنات', route: '/components'),
          const _NavLink('المساعدة'),
        ],
        const Spacer(),
        GestureDetector(
          key: const Key('home.signOut'),
          onTap: onSignOut,
          child: Tooltip(
            message: 'تسجيل الخروج',
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  gradient: _tint.gradient,
                  borderRadius: BorderRadius.circular(12)),
              child: Text(initial,
                  style: TextStyle(
                      color: _tint.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 14)),
            ),
          ),
        ),
      ],
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink(this.label, {this.active = false, this.route});

  final String label;
  final bool active;
  final String? route;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: route == null
            ? null
            : () => Navigator.of(context).pushNamed(route!),
        child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13),
        child: Text(label,
            style: TextStyle(
                color: active ? Midnight.ink : Midnight.muted,
                fontSize: 13.5,
                fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
      ));
}

class _PageHead extends StatelessWidget {
  const _PageHead({required this.first, required this.wide});

  final String first;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('تطبيقاتي',
            style: TextStyle(
                color: Midnight.ink, fontSize: 27, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(
            first.isEmpty
                ? 'كل تطبيقاتك وحالتها من مكان واحد'
                : 'أهلًا $first — كل تطبيقاتك وحالتها من مكان واحد',
            style: const TextStyle(color: Midnight.muted, fontSize: 13)),
      ],
    );
    final button = SizedBox(
      width: 160,
      child: GradientButton(
          tint: _tint, label: '+ تطبيق جديد', onPressed: () {}),
    );
    if (!wide) {
      return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [titles, const SizedBox(height: 14), button]);
    }
    return Row(children: [Expanded(child: titles), button]);
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.wide});

  final bool wide;

  static const _items = [
    ('٢', 'تطبيقات', true),
    ('١', 'جاهز للتحميل', false),
    ('٣', 'بناءات منفّذة', false),
    ('٩', 'مكوّنات مستخدمة', false),
  ];

  @override
  Widget build(BuildContext context) {
    Widget tile((String, String, bool) s) => GlassCard(
          radius: 18,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              s.$3
                  ? GradientText(s.$1,
                      tint: _tint,
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w800))
                  : Text(s.$1,
                      style: const TextStyle(
                          color: Midnight.ink,
                          fontSize: 26,
                          fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(s.$2,
                  style:
                      const TextStyle(color: Midnight.muted, fontSize: 12)),
            ],
          ),
        );
    if (wide) {
      return Row(children: [
        for (var i = 0; i < _items.length; i++) ...[
          if (i > 0) const SizedBox(width: 16),
          Expanded(child: tile(_items[i])),
        ],
      ]);
    }
    return Column(children: [
      for (var r = 0; r < 2; r++) ...[
        if (r > 0) const SizedBox(height: 12),
        Row(children: [
          Expanded(child: tile(_items[r * 2])),
          const SizedBox(width: 12),
          Expanded(child: tile(_items[r * 2 + 1])),
        ]),
      ],
    ]);
  }
}

class _AppsGrid extends StatelessWidget {
  const _AppsGrid({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    const readyCard = _AppCard(
      name: 'مطعم الشرق',
      type: 'مطعم وتوصيل · أندرويد',
      badge: '● جاهز',
      ready: true,
      iconColor: Color(0xFFFB923C),
      icon: Icons.restaurant_menu,
      meta: ['الإصدار ١٫٠٫٠', 'آخر بناء: اليوم ٤:٥٨ ص', '٢٦ شاشة'],
      actions: ['تحميل APK', 'لوحة التحكم', 'التفاصيل'],
    );
    const buildingCard = _AppCard(
      name: 'متجر برج التقنية',
      type: 'متجر إلكتروني · أندرويد',
      badge: '● قيد البناء',
      ready: false,
      iconColor: Color(0xFF8B5CF6),
      icon: Icons.layers_outlined,
      meta: ['الإصدار ١٫٠٫٠', 'بدأ منذ دقيقتين', '٢٤ شاشة'],
      actions: ['متابعة البناء', 'التفاصيل'],
      progress: .64,
    );
    final newCard = Container(
      constraints: const BoxConstraints(minHeight: 190),
      decoration: BoxDecoration(
        color: const Color(0x05FFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x33FFFFFF), width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: Midnight.glass2,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Midnight.line)),
            child: const Text('+',
                style: TextStyle(color: Midnight.ink, fontSize: 22)),
          ),
          const SizedBox(height: 10),
          const Text('ابنِ تطبيقًا جديدًا',
              style: TextStyle(
                  color: Midnight.muted,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          const Text('من قالب جاهز في ٤ خطوات',
              style: TextStyle(color: Midnight.muted, fontSize: 11)),
        ],
      ),
    );
    if (!wide) {
      return Column(children: [
        readyCard,
        const SizedBox(height: 16),
        buildingCard,
        const SizedBox(height: 16),
        newCard,
      ]);
    }
    // RTL: the first child sits on the right, as in the design.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(child: readyCard),
        const SizedBox(width: 18),
        const Expanded(child: buildingCard),
        const SizedBox(width: 18),
        Expanded(child: newCard),
      ],
    );
  }
}

class _AppCard extends StatelessWidget {
  const _AppCard({
    required this.name,
    required this.type,
    required this.badge,
    required this.ready,
    required this.iconColor,
    required this.icon,
    required this.meta,
    required this.actions,
    this.progress,
  });

  final String name;
  final String type;
  final String badge;
  final bool ready;
  final Color iconColor;
  final IconData icon;
  final List<String> meta;
  final List<String> actions;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final badgeColor =
        ready ? const Color(0xFF2DD4BF) : const Color(0xFFFBBF24);
    return GlassCard(
      radius: 20,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        iconColor.withValues(alpha: .28),
                        const Color(0xFF140F24)
                      ]),
                  border:
                      Border.all(color: iconColor.withValues(alpha: .35)),
                ),
                child: Icon(icon, size: 22, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            color: Midnight.ink,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(type,
                        style: const TextStyle(
                            color: Midnight.muted, fontSize: 11)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(999),
                  border:
                      Border.all(color: badgeColor.withValues(alpha: .3)),
                ),
                child: Text(badge,
                    style: TextStyle(
                        color: badgeColor,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            children: [
              for (final m in meta)
                Text(m,
                    style: const TextStyle(
                        color: Midnight.muted, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 14),
          if (progress != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 7,
                child: Stack(children: [
                  const Positioned.fill(
                      child: ColoredBox(color: Color(0x12FFFFFF))),
                  Positioned.fill(
                    child: FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: progress,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [
                          Color(0xFFFBBF24),
                          Color(0xFFF97316)
                        ])),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 6),
            const Text('٦٤٪ — الاختبارات الآلية جارية…',
                style: TextStyle(color: Color(0xFFFBBF24), fontSize: 10.5)),
            const SizedBox(height: 13),
          ],
          Row(
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(width: 9),
                Expanded(child: _MiniButton(actions[i], primary: ready && i == 0)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton(this.label, {required this.primary});

  final String label;
  final bool primary;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: primary ? _tint.gradient : null,
          color: primary ? null : Midnight.glass2,
          borderRadius: BorderRadius.circular(11),
          border: primary ? null : Border.all(color: Midnight.line),
        ),
        child: Text(label,
            style: TextStyle(
                color: primary ? _tint.ink : Midnight.ink,
                fontSize: 12,
                fontWeight: FontWeight.w700)),
      );
}

class _Activity extends StatelessWidget {
  const _Activity();

  static const _rows = [
    ('اكتمل بناء «مطعم الشرق» — الإصدار ١٫٠٫٠ جاهز للتحميل', 'اليوم ٤:٥٨ ص',
        Color(0xFF2DD4BF)),
    ('بدأ بناء «متجر برج التقنية» — الاختبارات الآلية جارية', 'اليوم ٤:٥٦ ص',
        Color(0xFFFBBF24)),
    ('أُضيف مكوّن «دردشة الدعم» إلى مشروع مطعم الشرق', 'أمس ١١:٣٤ م',
        Color(0xFF8B5CF6)),
  ];

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('آخر النشاطات',
              style: TextStyle(
                  color: Midnight.ink,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (var i = 0; i < _rows.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                  border: i == _rows.length - 1
                      ? null
                      : const Border(
                          bottom: BorderSide(color: Color(0x0DFFFFFF)))),
              child: Row(
                children: [
                  Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle, color: _rows[i].$3)),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(_rows[i].$1,
                        style: const TextStyle(
                            color: Midnight.ink, fontSize: 12.5)),
                  ),
                  Text(_rows[i].$2,
                      style: const TextStyle(
                          color: Midnight.muted, fontSize: 10.5)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
