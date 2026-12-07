import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../pages/templates_page.dart';
import 'package:app_core/app_core.dart';

import '../app_pages.dart';
import '../apps_store.dart';
import 'platform_features.dart';

/// The platform's landing page after sign-in. It shows the platform itself
/// (what it does, what it contains, what is coming). It never lists the
/// client's apps: those live on their own page, opened from the "تطبيقاتي"
/// tab ('/apps').
class HomePalette {
  static const Color blue = Color(0xFF8C3B23);
  static const Color blueDark = Color(0xFF6E2E1B);
  static const Color ink = Color(0xFF17150F);
  static const Color body = Color(0xFF544D42);
  static const Color muted = Color(0xFF544D42);
  static const Color line = Color(0xFFDED8CE);
  static const Color card = Color(0xFFFBF8F2);
  static const String font = 'Cairo';
}

/// Arabic-Indic digits: the platform prints its numbers the same way
/// everywhere, so the landing page does not mix 29 and ٢٩.
String _arDigits(String s) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return s
      .split('')
      .map((c) {
        final i = '0123456789'.indexOf(c);
        return i < 0 ? c : d[i];
      })
      .join();
}

const String _heroAsset = 'assets/home/hero_glass.webp';
const String _handAsset = 'assets/home/hand_phone.webp';
const String _ctaAsset = 'assets/home/cta_glass.webp';

class PlatformHomePage extends StatefulWidget {
  PlatformHomePage({super.key, required this.features, AppsStore? store})
    : store = store ?? AppsStore.instance;

  final List<FeatureModule> features;
  final AppsStore store;

  static const Key heroKey = Key('home.hero');
  static const Key newAppKey = Key('home.newApp');
  static const Key appsTabKey = Key('home.tab.apps');

  @override
  State<PlatformHomePage> createState() => _PlatformHomePageState();
}

void _push(BuildContext context, Widget page) => Navigator.of(context).push(
  PageRouteBuilder<void>(
    pageBuilder: (_, _, _) => page,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
  ),
);

class _PlatformHomePageState extends State<PlatformHomePage> {
  bool _warmed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_warmed) return;
    _warmed = true;
    // The two lower pictures start loading right away so they are ready by
    // the time the visitor scrolls to them.
    for (final a in [_handAsset, _ctaAsset]) {
      precacheImage(AssetImage(a), context).catchError((_) {});
    }
  }

  void _newApp() => _push(
    context,
    NewAppWizard(features: widget.features, store: widget.store),
  );
  void _apps() => Navigator.of(context).pushNamed('/apps');
  void _templates() => _push(
    context,
    TemplatesPage(
      features: widget.features,
      store: widget.store,
      onPick: (ctx, t) => _push(
        ctx,
        NewAppWizard(features: widget.features, store: widget.store, initial: t),
      ),
    ),
  );
  void _help() => _push(context, const HelpPage());
  void _components() => Navigator.of(context).pushNamed('/components');

  @override
  Widget build(BuildContext context) {
    final auth = widget.features.whereType<AuthFeature>().firstOrNull;
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 900;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F2EA),
        body: BlocBuilder<AuthCubit, AuthState>(
          bloc: auth?.cubit,
          builder: (context, state) {
            final session = state is AuthSignedIn ? state.session : null;
            final name = (session?.displayName.isNotEmpty ?? false)
                ? session!.displayName
                : (session?.email ?? '');
            // The new-app wizard saves to this store, so it needs the signed-in
            // user even though this page never lists the apps.
            widget.store.bindUser(session?.userId);
            return SingleChildScrollView(
              child: DefaultTextStyle.merge(
                style: const TextStyle(
                  fontFamily: HomePalette.font,
                  color: HomePalette.ink,
                ),
                child: _Page(
                  wide: wide,
                  width: w,
                  featureCount: widget.features.length,
                  name: name,
                  onSignOut: auth?.cubit.signOut,
                  onNew: _newApp,
                  onApps: _apps,
                  onTemplates: _templates,
                  onComponents: _components,
                  onHelp: _help,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({
    required this.wide,
    required this.width,
    required this.name,
    required this.featureCount,
    required this.onSignOut,
    required this.onNew,
    required this.onApps,
    required this.onTemplates,
    required this.onComponents,
    required this.onHelp,
  });

  final bool wide;
  final double width;
  final String name;

  /// How many features this build registers: the stats band counts them
  /// instead of printing a number someone typed once.
  final int featureCount;
  final VoidCallback? onSignOut;
  final VoidCallback onNew;
  final VoidCallback onApps;
  final VoidCallback onTemplates;
  final VoidCallback onComponents;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    final pad = wide ? 0.0 : 20.0;
    Widget boxed(Widget c) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1240),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: pad),
          child: c,
        ),
      ),
    );
    Widget band(Widget c, {Color color = const Color(0x80FFFFFF)}) => Container(
      decoration: BoxDecoration(
        color: color,
        border: Border.symmetric(
          horizontal: BorderSide(color: HomePalette.line),
        ),
      ),
      child: boxed(c),
    );
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF1ECE2), Color(0xFFF6F2EA), Color(0xFFF3EEE5)],
          stops: [0, .3, 1],
        ),
      ),
      child: Column(
        children: [
          boxed(
            _Nav(
              wide: wide,
              name: name,
              onSignOut: onSignOut,
              onNew: onNew,
              onApps: onApps,
              onTemplates: onTemplates,
              onComponents: onComponents,
              onHelp: onHelp,
            ),
          ),
          boxed(
            _Hero(
              wide: wide,
              onNew: onNew,
              onTemplates: onTemplates,
              featureCount: featureCount,
            ),
          ),
          band(_TechStrip(wide: wide)),
          boxed(
            _Features(
              wide: wide,
              onTemplates: onTemplates,
              onComponents: onComponents,
              onHelp: onHelp,
              featureCount: featureCount,
            ),
          ),
          band(
            _Stats(
              wide: wide,
              featureCount: featureCount,
              templateCount: AppTemplate.all.length,
              stepCount: wizardSteps.length,
            ),
          ),
          band(_PhoneSection(wide: wide), color: const Color(0xFFF1ECE2)),
          boxed(_Soon(wide: wide)),
          const SizedBox(height: 64),
          band(_CtaBand(wide: wide, onNew: onNew, onHelp: onHelp)),
          boxed(const _Footer()),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- nav

class _Nav extends StatelessWidget {
  const _Nav({
    required this.wide,
    required this.name,
    required this.onSignOut,
    required this.onNew,
    required this.onApps,
    required this.onTemplates,
    required this.onComponents,
    required this.onHelp,
  });

  final bool wide;
  final String name;
  final VoidCallback? onSignOut;
  final VoidCallback onNew;
  final VoidCallback onApps;
  final VoidCallback onTemplates;
  final VoidCallback onComponents;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? 'ب' : name.characters.first;
    Widget link(String l, {VoidCallback? f, bool active = false, Key? k}) =>
        GestureDetector(
          key: k,
          behavior: HitTestBehavior.opaque,
          onTap: f,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Text(
              l,
              style: TextStyle(
                fontSize: 14,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                color: active ? HomePalette.blueDark : const Color(0xFF544D42),
              ),
            ),
          ),
        );
    final avatar = GestureDetector(
      key: const Key('home.signOut'),
      onTap: onSignOut,
      child: Tooltip(
        message: 'تسجيل الخروج',
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFFDED8CE),
            shape: BoxShape.circle,
          ),
          child: Text(
            initial,
            style: const TextStyle(
              color: HomePalette.blueDark,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
    final top = SizedBox(
      height: 78,
      child: Row(
        children: [
          const _Logo(),
          if (wide) ...[
            const Spacer(),
            link('الرئيسية', active: true),
            link('تطبيقاتي', f: onApps, k: PlatformHomePage.appsTabKey),
            link('القوالب', f: onTemplates),
            link('المكوّنات', f: onComponents),
            link('المساعدة', f: onHelp),
          ],
          const Spacer(),
          if (wide) ...[
            _Btn('تطبيق جديد', onNew, key: PlatformHomePage.newAppKey),
            const SizedBox(width: 14),
          ],
          avatar,
        ],
      ),
    );
    if (wide) return top;
    return Column(
      children: [
        top,
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              link('الرئيسية', active: true),
              link('تطبيقاتي', f: onApps, k: PlatformHomePage.appsTabKey),
              link('القوالب', f: onTemplates),
              link('المكوّنات', f: onComponents),
              link('المساعدة', f: onHelp),
            ],
          ),
        ),
      ],
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          gradient: const LinearGradient(
            colors: [Color(0xFFB06A4E), Color(0xFF6E2E1B)],
          ),
        ),
        child: Center(
          child: Transform.rotate(
            angle: .785,
            child: Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 10),
      const Text(
        'منصة بَنّاء',
        style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
      ),
    ],
  );
}

class _Btn extends StatelessWidget {
  const _Btn(
    this.label,
    this.onTap, {
    super.key,
    this.outline = false,
    this.large = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool outline;
  final bool large;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: large ? 28 : 22,
          vertical: large ? 15 : 12,
        ),
        decoration: BoxDecoration(
          color: outline ? const Color(0xB3FFFFFF) : const Color(0xFF17150F),
          borderRadius: BorderRadius.circular(11),
          border: outline ? Border.all(color: const Color(0xFFDED8CE)) : null,
          boxShadow: outline
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x1A17150F),
                    blurRadius: 24,
                    offset: Offset(0, 10),
                    spreadRadius: -8,
                  ),
                ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: outline ? const Color(0xFF17150F) : Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: large ? 15 : 14,
          ),
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------- hero

class _Hero extends StatelessWidget {
  const _Hero({
    required this.wide,
    required this.onNew,
    required this.onTemplates,
    required this.featureCount,
  });

  final bool wide;
  final VoidCallback onNew;
  final VoidCallback onTemplates;
  final int featureCount;

  @override
  Widget build(BuildContext context) {
    final titleSize = wide ? 78.0 : 44.0;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'أهلًا بيك في منصة بَنّاء',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF544D42),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'ابنِ تطبيقك\nبمكوّنات جاهزة',
          style: TextStyle(
            fontSize: titleSize,
            height: 1.1,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
          ),
        ),
        Text(
          'من غير كود',
          style: TextStyle(
            fontSize: titleSize,
            height: 1.1,
            fontWeight: FontWeight.w800,
            color: HomePalette.blue,
          ),
        ),
        const SizedBox(height: 20),
        const SizedBox(
          width: 500,
          child: Text(
            'اختار القالب والمكوّنات، شوف المعاينة الحية، وحمل تطبيق Android جاهز. كل ده من مكان واحد.',
            style: TextStyle(
              fontSize: 18,
              height: 1.85,
              color: HomePalette.body,
            ),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 14,
          runSpacing: 12,
          children: [
            _Btn('تطبيق جديد', onNew, large: true),
            _Btn('شوف القوالب', onTemplates, outline: true, large: true),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          '$featureCount ميزة جاهزة في كتالوج واحد',
          style: const TextStyle(fontSize: 13, color: HomePalette.muted),
        ),
      ],
    );
    const art = AspectRatio(
      aspectRatio: 1048 / 775,
      child: Image(
        image: AssetImage(_heroAsset),
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      ),
    );
    if (!wide) {
      return Padding(
        key: PlatformHomePage.heroKey,
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [text, const SizedBox(height: 24), art],
        ),
      );
    }
    return ConstrainedBox(
      key: PlatformHomePage.heroKey,
      constraints: const BoxConstraints(minHeight: 600),
      child: Row(
        children: [
          Expanded(
            flex: 11,
            child: Align(alignment: Alignment.centerRight, child: text),
          ),
          const Expanded(
            flex: 10,
            child: Align(alignment: Alignment.center, child: art),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- strips

class _TechStrip extends StatelessWidget {
  const _TechStrip({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    const items = ['Flutter', 'Android', 'PostgreSQL', 'Cloudflare', 'Google'];
    final children = [
      for (final s in items)
        Text(
          s,
          style: TextStyle(
            fontSize: wide ? 26 : 20,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF544D42),
          ),
        ),
    ];
    return SizedBox(
      height: wide ? 84 : 120,
      child: wide
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: children,
            )
          : Center(
              child: Wrap(
                spacing: 26,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: children,
              ),
            ),
    );
  }
}

class _Features extends StatelessWidget {
  const _Features({
    required this.wide,
    required this.onTemplates,
    required this.onComponents,
    required this.onHelp,
    required this.featureCount,
  });

  final int featureCount;
  final bool wide;
  final VoidCallback onTemplates;
  final VoidCallback onComponents;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'طريقة أذكى\nلبناء تطبيقك',
          style: TextStyle(
            fontSize: 34,
            height: 1.25,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'كل اللي تحتاجه عشان تحوّل فكرتك لتطبيق شغال.',
          style: TextStyle(fontSize: 14, height: 1.7, color: HomePalette.muted),
        ),
        const SizedBox(height: 16),
        _Link('كيف يشتغل', onHelp),
      ],
    );
    final cards = [
      _FeatureCard(
        icon: Icons.view_agenda_outlined,
        title: 'اختار القالب',
        text: 'متجر أو مطعم أو حجوزات، أو ابدأ بتطبيق فارغ.',
        link: 'القوالب',
        onTap: onTemplates,
      ),
      _FeatureCard(
        icon: Icons.auto_awesome,
        title: 'ركّب المكوّنات',
        text: 'اختار من $featureCount ميزة جاهزة وشوف المعاينة الحية.',
        link: 'المكوّنات',
        onTap: onComponents,
      ),
      _FeatureCard(
        icon: Icons.download_rounded,
        title: 'ابنِ وحمل',
        text: 'تطبيق Android جاهز كملف APK أو AAB، وكود Flutter.',
        link: 'كيف يشتغل',
        onTap: onHelp,
      ),
    ];
    if (!wide) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            intro,
            const SizedBox(height: 20),
            for (final c in cards) ...[c, const SizedBox(height: 14)],
            const SizedBox(height: 4),
            const _ComingSoon(),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 260,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: intro,
                  ),
                ),
                const SizedBox(width: 22),
                for (var i = 0; i < cards.length; i++) ...[
                  Expanded(child: cards[i]),
                  if (i < cards.length - 1) const SizedBox(width: 22),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _ComingSoon(wide: true),
        ],
      ),
    );
  }
}

/// What is not built yet, said plainly: nothing here is claimable as done.
class _ComingSoon extends StatelessWidget {
  const _ComingSoon({this.wide = false});

  final bool wide;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('home.coming-soon'),
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    decoration: BoxDecoration(
      color: HomePalette.blue.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: HomePalette.blue.withValues(alpha: 0.18)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(
              Icons.point_of_sale_outlined,
              size: 18,
              color: HomePalette.blue,
            ),
            SizedBox(width: 8),
            Text(
              'قريب',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: HomePalette.blue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'نظام نقاط بيع ومخزون للصيدليات والسوبرماركت — لسه مش مبني، بنجهّزه بعد باقي القايمة.',
          style: TextStyle(fontSize: 12.5, height: 1.7, color: HomePalette.muted),
        ),
      ],
    ),
  );
}

class _Link extends StatelessWidget {
  const _Link(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Text(
        '$label ←',
        style: const TextStyle(
          color: HomePalette.blue,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    ),
  );
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.text,
    required this.link,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String text;
  final String link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(26),
    decoration: _cardDecoration(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFEFE8DB),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: HomePalette.blue, size: 24),
        ),
        const SizedBox(height: 30),
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            height: 1.7,
            color: HomePalette.muted,
          ),
        ),
        const SizedBox(height: 18),
        _Link(link, onTap),
      ],
    ),
  );
}

BoxDecoration _cardDecoration() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: const Color(0xFFDED8CE)),
  boxShadow: const [
    BoxShadow(
      color: Color(0x59243CE6),
      blurRadius: 44,
      offset: Offset(0, 20),
      spreadRadius: -26,
    ),
  ],
);

class _Stats extends StatelessWidget {
  const _Stats({
    required this.wide,
    required this.featureCount,
    required this.templateCount,
    required this.stepCount,
  });
  final bool wide;
  final int featureCount;
  final int templateCount;
  final int stepCount;

  @override
  Widget build(BuildContext context) {
    // Every number here is counted, never typed: the features this build
    // registers, the templates the app ships, the wizard's own steps and the
    // two download formats the build produces.
    final data = [
      (_arDigits('$featureCount'), 'ميزة جاهزة'),
      (_arDigits('$templateCount'), 'قوالب للبداية'),
      (_arDigits('$stepCount'), 'خطوات لبناء تطبيقك'),
      ('٢', 'صيغة تحميل: APK و AAB'),
    ];
    Widget cell((String, String) d, {bool last = false}) => Container(
      padding: EdgeInsets.symmetric(
        horizontal: wide ? 28 : 12,
        vertical: wide ? 0 : 18,
      ),
      decoration: BoxDecoration(
        border: Border(
          left: last || !wide
              ? BorderSide.none
              : const BorderSide(color: HomePalette.line),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            d.$1,
            style: TextStyle(
              fontSize: wide ? 44 : 34,
              height: 1.15,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            d.$2,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF544D42),
            ),
          ),
        ],
      ),
    );
    if (wide) {
      return SizedBox(
        height: 112,
        child: Row(
          children: [
            for (var i = 0; i < data.length; i++)
              Expanded(child: cell(data[i], last: i == data.length - 1)),
          ],
        ),
      );
    }
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: cell(data[0])),
            Expanded(child: cell(data[1])),
          ],
        ),
        Row(
          children: [
            Expanded(child: cell(data[2])),
            Expanded(child: cell(data[3])),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- phone

class _PhoneSection extends StatelessWidget {
  const _PhoneSection({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final titleSize = wide ? 58.0 : 38.0;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'التطبيق',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF544D42),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'تطبيقك',
          style: TextStyle(
            fontSize: titleSize,
            height: 1.12,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          'في إيدك',
          style: TextStyle(
            fontSize: titleSize,
            height: 1.12,
            fontWeight: FontWeight.w800,
            color: HomePalette.blue,
          ),
        ),
        const SizedBox(height: 18),
        const SizedBox(
          width: 430,
          child: Text(
            'شوف تطبيقك على شاشة موبايل حقيقية قبل ما تبنيه، وحمله جاهز للتجربة والنشر.',
            style: TextStyle(
              fontSize: 17,
              height: 1.85,
              color: HomePalette.body,
            ),
          ),
        ),
        const SizedBox(height: 26),
        const Wrap(
          spacing: 14,
          runSpacing: 10,
          children: [_Store('APK'), _Store('AAB')],
        ),
      ],
    );
    final art = Stack(
      clipBehavior: Clip.none,
      children: [
        const AspectRatio(
          aspectRatio: 1094 / 853,
          child: Image(
            image: AssetImage(_handAsset),
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
          ),
        ),
        Positioned(
          right: wide ? -10 : 0,
          top: wide ? 90 : 20,
          child: const _GlassChip(
            Icons.visibility_outlined,
            'معاينة حية',
            'قبل ما تبني',
          ),
        ),
        Positioned(
          left: wide ? 0 : 0,
          top: wide ? 40 : 4,
          child: const _GlassChip(Icons.code, 'كود Flutter', 'قابل للتصدير'),
        ),
      ],
    );
    if (!wide) {
      return Padding(
        padding: const EdgeInsets.only(top: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [text, const SizedBox(height: 28), art],
        ),
      );
    }
    return SizedBox(
      height: 560,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            flex: 10,
            child: Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 120),
                child: text,
              ),
            ),
          ),
          Expanded(flex: 11, child: art),
        ],
      ),
    );
  }
}

class _Store extends StatelessWidget {
  const _Store(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
    decoration: BoxDecoration(
      color: HomePalette.ink,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'تحميل',
          style: TextStyle(
            color: Color(0xCCFFFFFF),
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class _GlassChip extends StatelessWidget {
  const _GlassChip(this.icon, this.title, this.sub);
  final IconData icon;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: const Color(0xD9FFFFFF),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xE6FFFFFF)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x332F6BFF),
          blurRadius: 30,
          offset: Offset(0, 14),
          spreadRadius: -10,
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFEFE8DB),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: HomePalette.blue, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
            Text(
              sub,
              style: const TextStyle(fontSize: 12, color: Color(0xFF544D42)),
            ),
          ],
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------- soon

class _Soon extends StatelessWidget {
  const _Soon({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final items = platformFeatures.where((f) => !f.isDelivery).toList();
    final head = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: 'قدرات '),
                    TextSpan(
                      text: 'قادمة للمنصة',
                      style: TextStyle(color: HomePalette.blue),
                    ),
                  ],
                ),
                style: TextStyle(
                  fontSize: wide ? 32 : 26,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'إضافات هتتوفر في المنصة نفسها، مش جزء من تسليم تطبيق معيّن.',
                style: TextStyle(fontSize: 14, color: HomePalette.muted),
              ),
            ],
          ),
        ),
      ],
    );
    Widget card(PlatformFeature f) => GestureDetector(
      onTap: () => _push(context, PlatformFeaturePage(feature: f)),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: _cardDecoration(),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFE8DB),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(f.icon, color: HomePalette.blue, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      f.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: HomePalette.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1ECE2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'قريبًا',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF544D42),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final cols = wide ? 4 : 1;
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += cols) {
      final slice = items.skip(i).take(cols).toList();
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = 0; j < cols; j++) ...[
                  Expanded(
                    child: j < slice.length ? card(slice[j]) : const SizedBox(),
                  ),
                  if (j < cols - 1) const SizedBox(width: 20),
                ],
              ],
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.only(top: wide ? 24 : 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [head, const SizedBox(height: 22), ...rows],
      ),
    );
  }
}

// ---------------------------------------------------------------- cta

class _CtaBand extends StatelessWidget {
  const _CtaBand({
    required this.wide,
    required this.onNew,
    required this.onHelp,
  });
  final bool wide;
  final VoidCallback onNew;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    final titleSize = wide ? 52.0 : 34.0;
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'جاهز تبدأ؟',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF544D42),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'حوّل فكرتك',
          style: TextStyle(
            fontSize: titleSize,
            height: 1.12,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          'لتطبيق شغال',
          style: TextStyle(
            fontSize: titleSize,
            height: 1.12,
            fontWeight: FontWeight.w800,
            color: HomePalette.blue,
          ),
        ),
      ],
    );
    final mid = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 360,
          child: Text(
            'ابدأ من قالب جاهز وخلّص تطبيقك في ٤ خطوات.',
            style: TextStyle(
              fontSize: 16,
              height: 1.85,
              color: HomePalette.body,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 14,
          runSpacing: 10,
          children: [
            _Btn('تطبيق جديد', onNew, large: true),
            _Btn('المساعدة', onHelp, outline: true, large: true),
          ],
        ),
      ],
    );
    const art = AspectRatio(
      aspectRatio: 760 / 659,
      child: Image(
        image: AssetImage(_ctaAsset),
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      ),
    );
    if (!wide) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            left,
            const SizedBox(height: 20),
            mid,
            const SizedBox(height: 20),
            const Center(child: SizedBox(width: 260, child: art)),
          ],
        ),
      );
    }
    return SizedBox(
      height: 320,
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Align(alignment: Alignment.centerRight, child: left),
          ),
          Expanded(
            flex: 5,
            child: Align(alignment: Alignment.center, child: mid),
          ),
          const Expanded(
            flex: 3,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: art,
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 80,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '© منصة بَنّاء',
          style: TextStyle(fontSize: 12, color: Color(0xFF544D42)),
        ),
        Text(
          'صُنع لأصحاب الأفكار',
          style: TextStyle(fontSize: 12, color: Color(0xFF544D42)),
        ),
      ],
    ),
  );
}
