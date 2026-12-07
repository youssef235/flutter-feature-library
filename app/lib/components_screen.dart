import 'package:app_core/app_core.dart';

import 'pages/labels.dart';

import 'ui/pui.dart';

import 'package:material_ui/material_ui.dart';

MidnightTint get _tint => MidnightTint.platform;

/// "المكوّنات" page of بَنّاء: every composed feature module, each opening
/// its own entry screen. Host code, reached from the home navigation.
class ComponentsScreen extends StatefulWidget {
  const ComponentsScreen({super.key, required this.features, this.appName});

  final List<FeatureModule> features;

  /// Set in generated apps: replaces the platform branding with the app's own.
  final String? appName;

  static const Map<String, String> _arabicTitles = {
    'auth': 'الحسابات وتسجيل الدخول',
    'profile': 'الملف الشخصي',
    'settings': 'الإعدادات',
    'notifications': 'الإشعارات',
    'theme_mode': 'المظهر (فاتح / داكن)',
    'addresses': 'العناوين',
    'booking_branches': 'فروع الحجز',
    'booking_catalog': 'كتالوج الحجوزات',
    'booking_chat': 'دردشة الحجز',
    'booking_flow': 'خطوات الحجز',
    'booking_rating': 'تقييم الحجز',
    'booking_reminders': 'تذكيرات الحجز',
    'booking_search': 'بحث الحجوزات',
    'cart': 'السلة',
    'catalog': 'قائمة الطعام',
    'coupons': 'الكوبونات',
    'favorites': 'المفضلة',
    'loyalty': 'نقاط الولاء',
    'my_bookings': 'حجوزاتي',
    'orders': 'الطلبات',
    'rating': 'التقييم',
    'store_cart': 'سلة المتجر',
    'store_catalog': 'كتالوج المتجر',
    'store_coupons': 'كوبونات المتجر',
    'store_favorites': 'مفضلة المتجر',
    'store_orders': 'طلبات المتجر',
    'store_payment': 'الدفع',
    'store_support': 'دعم المتجر',
    'support': 'الدعم',
  };

  static String titleOf(FeatureModule f) => _arabicTitles[f.id] ?? f.title;

  @override
  State<ComponentsScreen> createState() => _ComponentsScreenState();
}

/// The group a feature belongs to, read from its own id: the store and the
/// booking templates carry a prefix, the restaurant pieces and the platform
/// basics are listed by name.
String _groupOf(String id) {
  if (id.startsWith('store_')) return 'المتجر';
  if (id.startsWith('booking_')) return 'الحجوزات';
  const restaurant = {
    'cart',
    'catalog',
    'coupons',
    'favorites',
    'loyalty',
    'my_bookings',
    'orders',
    'rating',
    'support',
  };
  if (restaurant.contains(id)) return 'المطعم';
  return 'أساسي';
}

class _ComponentsScreenState extends State<ComponentsScreen> {
  String _query = '';
  String? _group;

  List<FeatureModule> get _shown {
    final q = _query.trim().toLowerCase();
    return [
      for (final f in widget.features)
        if ((_group == null || _groupOf(f.id) == _group) &&
            (q.isEmpty ||
                ComponentsScreen.titleOf(f).toLowerCase().contains(q) ||
                f.id.toLowerCase().contains(q)))
          f,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final appName = widget.appName;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PuiScaffold(
        tint: _tint,
        child: ListView(
          padding: puiGutter(context),
          children: [
            if (appName == null)
              Row(
                children: [
                  const PuiBrand(),
                  const SizedBox(width: 14),
                  GestureDetector(
                    key: const Key('components.back'),
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const PuiChevron(size: 13),
                        const SizedBox(width: 6),
                        Text(
                          'تطبيقاتي',
                          style: TextStyle(color: Pui.muted, fontSize: 13.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            SizedBox(height: appName == null ? 28 : 36),
            Text(
              appName ?? 'المكوّنات',
              style: TextStyle(
                color: Pui.ink,
                fontSize: 27,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              appName == null
                  ? 'كل مكوّن جاهز يتركّب في تطبيقك — افتح أي واحد لتجربته'
                  : 'اختر القسم اللي تريده',
              style: TextStyle(color: Pui.muted, fontSize: 13),
            ),
            const SizedBox(height: 20),
            // Search, then one chip per group, then a row per component:
            // what it is, how many screens it brings, and one action.
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Pui.surface,
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: Pui.line),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, size: 17, color: Pui.muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      key: const Key('components.search'),
                      onChanged: (v) => setState(() => _query = v),
                      style: TextStyle(color: Pui.ink, fontSize: 13),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'دوّر على مكوّن',
                        hintStyle: TextStyle(
                          color: Pui.muted,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _GroupChip(
                    label: 'الكل',
                    active: _group == null,
                    onTap: () => setState(() => _group = null),
                  ),
                  for (final g in const [
                    'أساسي',
                    'المتجر',
                    'المطعم',
                    'الحجوزات',
                  ]) ...[
                    const SizedBox(width: 8),
                    _GroupChip(
                      label: g,
                      active: _group == g,
                      onTap: () => setState(() => _group = g),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Pui.surface,
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: Pui.line),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < _shown.length; i++) ...[
                    _FeatureRow(
                      feature: _shown[i],
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(_shown[i].initialRoute),
                    ),
                    if (i < _shown.length - 1)
                      Container(
                        height: 1,
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        color: Pui.line,
                      ),
                  ],
                  if (_shown.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          'مفيش مكوّن بالاسم ده.',
                          style: TextStyle(color: Pui.muted, fontSize: 12.5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupChip extends StatelessWidget {
  const _GroupChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        color: active ? Pui.accentSoft : Colors.transparent,
        border: Border.all(color: active ? Pui.accent : Pui.line),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? Pui.accent : Pui.muted,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.feature, required this.onTap});

  final FeatureModule feature;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final screens = feature.routes.length;
    return InkWell(
      key: Key('home.feature.${feature.id}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ComponentsScreen.titleOf(feature),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Pui.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${latinDigits(screens)} شاشات · ${_groupOf(feature.id)}',
                    style: TextStyle(color: Pui.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(color: Pui.line),
                  color: Pui.surface2,
                ),
                child: Text(
                  'افتح',
                  style: TextStyle(
                    color: Pui.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
