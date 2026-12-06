import 'package:app_core/app_core.dart';

import 'pages/page_frame.dart';
import 'ui/feature_art.dart';
import 'ui/pui.dart';

import 'package:material_ui/material_ui.dart';

MidnightTint get _tint => MidnightTint.platform;

/// "المكوّنات" page of بَنّاء: every composed feature module, each opening
/// its own entry screen. Host code, reached from the home navigation.
class ComponentsScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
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
            ResponsiveGrid(
              compact: true,
              children: [
                for (final f in features)
                  PuiCard(
                    key: Key('home.feature.${f.id}'),
                    padding: EdgeInsets.zero,
                    onTap: () =>
                        Navigator.of(context).pushNamed(f.initialRoute),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(22),
                          ),
                          child: FeatureArt(
                            id: f.id,
                            fallbackIcon: Icons.widgets_outlined,
                            height: 84,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                          child: Text(
                            _arabicTitles[f.id] ?? f.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Pui.ink,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
