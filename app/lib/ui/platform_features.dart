import 'package:material_ui/material_ui.dart';

import 'pui.dart';

/// The delivery and platform items of the builder. Each item opens a details
/// page. An item shows live values only where the backend really has them
/// (see `PlatformFeaturePage.statsLoader` and `live`); everything else says so
/// instead of printing an invented number.
class PlatformFeature {
  const PlatformFeature({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.status,
    required this.about,
    required this.stats,
    required this.rows,
    required this.rowsTitle,
    required this.actions,
    required this.steps,
    this.mine = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String status;
  final String about;
  final List<(String, String)> stats;
  final String rowsTitle;
  final List<(String, String, String)> rows; // title, detail, trailing
  final List<String> actions;
  final List<String> steps;

  /// One plain sentence: what the client receives, and whose it is. Empty for
  /// future platform capabilities, which are not part of any app's delivery.
  final String mine;

  bool get isDelivery => mine.isNotEmpty;
}

/// The one sample app every delivery page speaks about. It is built for
/// mobile only, so only mobile outputs are ever shown for it.
const String sampleAppName = 'مطعم الندى';

const List<PlatformFeature> platformFeatures = [
  PlatformFeature(
    id: 'apk',
    mine: 'ملف تثبيت تطبيقك جاهز',
    title: 'ملف APK',
    subtitle: 'تطبيق أندرويد جاهز للتثبيت',
    icon: Icons.android,
    status: 'جاهز',
    about: 'ملف التثبيت المباشر لتطبيقك على أجهزة أندرويد. تقدر تبعته لعملائك أو تجرّبه على جهازك قبل النشر.',
    // No invented numbers: size, version and per-ABI sizes are the build's
    // own data, which the backend does not report yet. The page fills them
    // from the live build when it has them.
    stats: [],
    rowsTitle: 'أنواع الملف',
    rows: [
      ('ARM 64', 'الأنسب لأغلب الأجهزة الحديثة', 'الافتراضي'),
      ('x86_64', 'للمحاكيات وبعض الأجهزة', 'من البناء'),
      ('Universal', 'يعمل على كل الأجهزة', 'من البناء'),
    ],
    actions: ['تنزيل APK', 'مشاركة رابط التنزيل'],
    steps: [
      'نزّل الملف على الجهاز',
      'اسمح بالتثبيت من مصدر خارجي',
      'افتح الملف وثبّت التطبيق',
    ],
  ),
  PlatformFeature(
    id: 'aab',
    mine: 'نسخة جوجل بلاي من تطبيقك',
    title: 'حزمة AAB',
    subtitle: 'الملف المطلوب للنشر على Google Play',
    icon: Icons.inventory_2_outlined,
    status: 'جاهز',
    about: 'صيغة Android App Bundle اللي بيطلبها متجر Google Play. المتجر نفسه بيولّد منها أصغر ملف لكل جهاز.',
    stats: [],
    rowsTitle: 'قبل الرفع على المتجر',
    rows: [
      ('حساب مطوّر Google Play', 'مطلوب مرة واحدة', 'خارجي'),
      ('التوقيع', 'من مفتاح التوقيع الخاص بتطبيقك', 'مفتاح'),
      ('سياسة الخصوصية', 'رابط صفحة السياسة', 'مطلوب'),
    ],
    actions: ['تنزيل AAB', 'دليل النشر'],
    steps: [
      'نزّل ملف AAB',
      'أنشئ التطبيق في Play Console',
      'ارفع الملف في مسار الإنتاج',
    ],
  ),
  PlatformFeature(
    id: 'signing-key',
    mine: 'مفتاح التوقيع الخاص بتطبيقك، مش بتاع حد غيرك',
    title: 'مفتاح التوقيع',
    subtitle: 'هوية تطبيقك على المتجر',
    icon: Icons.key_outlined,
    status: 'عرض فقط',
    about: 'المفتاح اللي بيثبت إن التحديثات جاية منك. المنصة مش بتعرض المفتاح ولا بصمته، وده مقصود.',
    // The algorithm, validity and alias of the real key are not reported by
    // the service, so the row stays empty instead of showing an example key.
    stats: [],
    rowsTitle: 'بصمات المفتاح (مثال)',
    // A fingerprint is real data or nothing.
    rows: [
      ('SHA-1', 'بيظهر بعد ما يتولّد مفتاحك', '—'),
      ('SHA-256', 'بيظهر بعد ما يتولّد مفتاحك', '—'),
    ],
    actions: ['تصدير نسخة احتياطية', 'توليد مفتاح جديد'],
    steps: [
      'احتفظ بنسخة احتياطية في مكان آمن',
      'لو ضاع المفتاح مش هتقدر تحدّث التطبيق على المتجر',
      'متشاركش المفتاح مع أي حد',
    ],
  ),
  PlatformFeature(
    id: 'source',
    mine: 'الكود الكامل لتطبيقك',
    title: 'كود المصدر',
    subtitle: 'مشروع Flutter كامل لتطبيقك',
    icon: Icons.code,
    status: 'جاهز',
    about: 'مشروع Flutter كامل قابل للتعديل والبناء على جهازك. السورس بيضم حزم الميزات كاملة، والشاشات المعروضة حسب اختيارك.',
    stats: [('اللغة', 'Dart'), ('الإطار', 'Flutter')],
    rowsTitle: 'هيكل المشروع (مثال)',
    rows: [
      ('lib/', 'الشاشات والمميزات', 'مجلد'),
      ('android/', 'إعدادات أندرويد', 'مجلد'),
      ('pubspec.yaml', 'الاعتماديات', 'ملف'),
      ('README.md', 'طريقة التشغيل والبناء', 'ملف'),
    ],
    actions: ['تنزيل كود المصدر (ZIP)'],
    steps: ['فك الضغط', 'شغّل flutter pub get', 'شغّل flutter run'],
  ),
  PlatformFeature(
    id: 'dashboard',
    mine: 'لوحة تحكم تدير بيها بيانات تطبيقك',
    title: 'لوحة التحكم',
    subtitle: 'داشبورد لإدارة تطبيقك بعد النشر',
    icon: Icons.dashboard_outlined,
    status: 'جاهز',
    about: 'حزمة ويب لإدارة الطلبات والمنتجات والعملاء. تُرفع على أي استضافة وتتصل بنفس بيانات التطبيق.',
    stats: [('النوع', 'Web')],
    rowsTitle: 'ما بداخلها',
    rows: [
      ('الطلبات', 'متابعة وتغيير الحالة', 'صفحة'),
      ('المنتجات', 'إضافة وتعديل', 'صفحة'),
      ('العملاء', 'قائمة وتفاصيل', 'صفحة'),
      ('الإعدادات', 'بيانات المتجر', 'صفحة'),
    ],
    actions: ['تنزيل حزمة الداشبورد'],
    steps: ['نزّل الحزمة', 'ارفعها على استضافة ثابتة', 'اربطها برابط الخدمة'],
  ),
  PlatformFeature(
    id: 'web',
    title: 'مواقع الويب',
    subtitle: 'نسخة ويب من تطبيقك',
    icon: Icons.language,
    status: 'قريبًا',
    about: 'نفس تطبيقك كموقع يفتح من المتصفح بدومين خاص بك. الصفحة دي شكل الميزة النهائي ببيانات مثال.',
    stats: [
      ('الدومين', 'alnada.example'),
      ('الحالة', 'غير منشور'),
      ('SSL', 'تلقائي'),
    ],
    rowsTitle: 'الإعدادات',
    rows: [
      ('الدومين', 'alnada.example', 'تعديل'),
      ('اللغة', 'العربية (RTL)', 'تعديل'),
      ('الأيقونة والعنوان', 'مطعم الندى', 'تعديل'),
    ],
    actions: ['نشر الموقع', 'ربط دومين'],
    steps: ['اختار الدومين', 'اضغط نشر', 'شارك الرابط مع عملائك'],
  ),
  PlatformFeature(
    id: 'ios',
    title: 'تطبيق iOS',
    subtitle: 'إصدار آيفون وآيباد',
    icon: Icons.phone_iphone,
    status: 'قريبًا',
    about: 'نسخة iOS من نفس التطبيق للنشر على App Store. الصفحة دي شكل الميزة النهائي ببيانات مثال.',
    stats: [
      ('الحد الأدنى', 'iOS 14'),
      ('Bundle ID', 'com.example.alnada'),
      ('الحالة', 'لم يُبنَ'),
    ],
    rowsTitle: 'المتطلبات',
    rows: [
      ('حساب Apple Developer', 'مطلوب (اشتراك سنوي)', 'خارجي'),
      ('شهادات التوقيع', 'تُنشأ من حسابك', 'مطلوب'),
      ('TestFlight', 'لتجربة التطبيق قبل النشر', 'اختياري'),
    ],
    actions: ['بناء إصدار iOS', 'ربط حساب Apple'],
    steps: ['اربط حساب Apple', 'ابنِ الإصدار', 'ارفعه على TestFlight'],
  ),
  PlatformFeature(
    id: 'erp',
    title: 'نظام ERP',
    subtitle: 'إدارة المخزون والحسابات للأعمال',
    icon: Icons.account_tree_outlined,
    status: 'قريبًا',
    about: 'تطبيق سطح مكتب (Flutter Desktop) لإدارة المخزون والمشتريات والحسابات، متصل ببيانات تطبيقك. الصفحة دي شكل الميزة النهائي ببيانات مثال.',
    stats: [
      ('المنصة', 'Windows / macOS'),
      ('الوحدات', '٦'),
      ('الحالة', 'لم يُبنَ'),
    ],
    rowsTitle: 'الوحدات',
    rows: [
      ('المخزون', 'أصناف وحركات وجرد', 'وحدة'),
      ('المشتريات', 'موردين وأوامر شراء', 'وحدة'),
      ('المبيعات', 'فواتير وعروض أسعار', 'وحدة'),
      ('الحسابات', 'قيود وتقارير', 'وحدة'),
    ],
    actions: ['بناء نسخة Desktop', 'اختيار الوحدات'],
    steps: ['اختار الوحدات', 'ابنِ نسخة سطح المكتب', 'ثبّتها واربطها ببياناتك'],
  ),
  PlatformFeature(
    id: 'crm',
    title: 'نظام CRM',
    subtitle: 'متابعة العملاء والفرص',
    icon: Icons.groups_outlined,
    status: 'قريبًا',
    about: 'تطبيق سطح مكتب (Flutter Desktop) لمتابعة العملاء والفرص والمهام. الصفحة دي شكل الميزة النهائي ببيانات مثال.',
    stats: [
      ('المنصة', 'Windows / macOS'),
      ('الوحدات', '٤'),
      ('الحالة', 'لم يُبنَ'),
    ],
    rowsTitle: 'الوحدات',
    rows: [
      ('العملاء', 'ملفات وسجل تواصل', 'وحدة'),
      ('الفرص', 'مراحل البيع', 'وحدة'),
      ('المهام', 'متابعات وتذكيرات', 'وحدة'),
      ('التقارير', 'أداء الفريق', 'وحدة'),
    ],
    actions: ['بناء نسخة Desktop', 'اختيار الوحدات'],
    steps: ['اختار الوحدات', 'ابنِ نسخة سطح المكتب', 'ثبّتها واربطها ببياناتك'],
  ),
];

final List<PlatformFeature> deliveryFeatures = [
  for (final f in platformFeatures)
    if (f.isDelivery) f,
];
final List<PlatformFeature> futureFeatures = [
  for (final f in platformFeatures)
    if (!f.isDelivery) f,
];

void showDemoDialog(BuildContext context, String action) {
  showDialog<void>(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: Pui.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Pui.line, width: 1.5),
        ),
        title: Text(action, style: PuiText.h3),
        content: const Text(
          'عرض توضيحي. الإجراء ده غير موصّل بعد بالخدمة الفعلية، فمفيش حاجة اتنفذت.',
          style: PuiText.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('تمام', style: TextStyle(color: Pui.accent)),
          ),
        ],
      ),
    ),
  );
}

Widget _featureCard(
  PlatformFeature f,
  void Function(PlatformFeature) onOpen,
  int index,
) => PuiCard(
  key: Key('platform.${f.id}'),
  onTap: () => onOpen(f),
  child: Row(
    children: [
      PuiIconTile(f.icon, index: index),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(f.title, style: PuiText.h3),
            Text(
              f.isDelivery ? f.mine : f.subtitle,
              style: PuiText.mut,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      PuiTag(f.status, tone: f.status == 'جاهز' ? PuiTone.ok : PuiTone.warn),
    ],
  ),
);

Widget _featureGrid(
  List<PlatformFeature> items,
  bool wide,
  void Function(PlatformFeature) onOpen,
) {
  final cols = wide ? 3 : 1;
  return LayoutBuilder(
    builder: (context, c) {
      const gap = 14.0;
      final w = (c.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (var i = 0; i < items.length; i++)
            SizedBox(width: w, child: _featureCard(items[i], onOpen, i)),
        ],
      );
    },
  );
}

/// Home screen: capabilities the platform itself will add later. They are not
/// part of any one app's delivery.
class PlatformFeaturesSection extends StatelessWidget {
  const PlatformFeaturesSection({
    super.key,
    required this.wide,
    required this.onOpen,
  });

  final bool wide;
  final void Function(PlatformFeature) onOpen;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text('قدرات قادمة للمنصة', style: PuiText.h3),
          const SizedBox(width: 8),
          const PuiTag('قريبًا', tone: PuiTone.warn),
        ],
      ),
      const SizedBox(height: 4),
      const Text(
        'إضافات هتتوفر في المنصة نفسها، مش جزء من تسليم تطبيق معيّن',
        style: PuiText.mut,
      ),
      const SizedBox(height: 12),
      _featureGrid(futureFeatures, wide, onOpen),
    ],
  );
}

/// Inside one app: only what was built for that app (mobile outputs).
class DeliverySection extends StatelessWidget {
  const DeliverySection({
    super.key,
    required this.appName,
    required this.wide,
    required this.onOpen,
  });

  final String appName;
  final bool wide;
  final void Function(PlatformFeature) onOpen;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text('تسليم تطبيقك', style: PuiText.h3),
          const SizedBox(width: 8),
          const PuiTag('بيانات مثال', tone: PuiTone.warn),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        'مخرجات بناء $appName (نسخة موبايل). كلها تخص تطبيقك أنت.',
        style: PuiText.mut,
      ),
      const SizedBox(height: 12),
      _featureGrid(deliveryFeatures, wide, onOpen),
    ],
  );
}

class PlatformFeaturePage extends StatefulWidget {
  const PlatformFeaturePage({
    super.key,
    required this.feature,
    this.appName = sampleAppName,
    this.live = const {},
    this.statsLoader,
    this.liveRows,
  });

  final String appName;

  /// Actions (by label) that are connected to the real service. Every other
  /// action says it is not available yet. Each returns the message to show.
  final Map<String, Future<String> Function()> live;

  /// The live values for the stat row (label, value), read from the real
  /// build. When it returns nothing the row is hidden: an unknown value is
  /// never replaced by a made-up one.
  final Future<List<(String, String)>> Function()? statsLoader;

  /// The live rows (title, detail, trailing), replacing the static ones.
  final List<(String, String, String)>? liveRows;

  final PlatformFeature feature;

  @override
  State<PlatformFeaturePage> createState() => _PlatformFeaturePageState();
}

class _PlatformFeaturePageState extends State<PlatformFeaturePage> {
  List<(String, String)>? _loadedStats;

  @override
  void initState() {
    super.initState();
    final loader = widget.statsLoader;
    if (loader == null) return;
    loader().then((v) {
      if (mounted) setState(() => _loadedStats = v);
    }).catchError((Object _) {
      if (mounted) setState(() => _loadedStats = const []);
    });
  }

  List<(String, String)> get _stats => _loadedStats ?? widget.feature.stats;
  List<(String, String, String)> get _rows =>
      widget.liveRows ?? widget.feature.rows;

  @override
  Widget build(BuildContext context) {
    final f = widget.feature;
    final live = widget.live;
    return PuiScaffold(
      child: ListView(
        padding: puiGutter(context, maxWidth: 960, bottom: 40),
        children: [
          Row(
            children: [
              const PuiBrand(),
              const Spacer(),
              GestureDetector(
                key: const Key('platform.back'),
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).maybePop(),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('→ رجوع', style: PuiText.mut),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              PuiIconTile(f.icon, index: platformFeatures.indexOf(f), size: 54),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.title, style: PuiText.h1),
                    Text(f.subtitle, style: PuiText.mut),
                  ],
                ),
              ),
              PuiTag(
                f.status,
                tone: f.status == 'جاهز' ? PuiTone.ok : PuiTone.neutral,
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: PuiTag('بيانات مثال', tone: PuiTone.warn),
          ),
          const SizedBox(height: 12),
          PuiCard(
            color: f.isDelivery ? Pui.accentSoft : Pui.warnSoft,
            padding: const EdgeInsets.all(12),
            child: Text(
              f.isDelivery
                  ? '${f.mine} (${widget.appName}). من مخرجات بناء نسخة الموبايل.'
                  : 'قدرة قادمة للمنصة نفسها، مش جزء من تسليم ${widget.appName}. '
                        'تطبيقك اتبنى كموبايل بس.',
              key: const Key('platform.owner_note'),
              style: PuiText.body,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            f.about,
            style: const TextStyle(color: Pui.muted, fontSize: 14, height: 1.8),
          ),
          const SizedBox(height: 18),
          if (_stats.isNotEmpty) ...[
            Row(
              children: [
                for (var i = 0; i < _stats.length; i++) ...[
                  Expanded(
                    child: PuiCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _stats[i].$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Pui.ink,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(_stats[i].$1, style: PuiText.mut),
                        ],
                      ),
                    ),
                  ),
                  if (i < _stats.length - 1) const SizedBox(width: 12),
                ],
              ],
            ),
            const SizedBox(height: 16),
          ],
          if (_rows.isNotEmpty)
          PuiCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(f.rowsTitle, style: PuiText.h3),
                const SizedBox(height: 8),
                for (final r in _rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.$1, style: PuiText.body),
                              Text(r.$2, style: PuiText.mut),
                            ],
                          ),
                        ),
                        PuiTag(r.$3),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PuiCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('الخطوات', style: PuiText.h3),
                const SizedBox(height: 8),
                for (var i = 0; i < f.steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Pui.primary,
                            border: Border.all(color: Pui.line, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: Pui.ink,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(f.steps[i], style: PuiText.body)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < f.actions.length; i++)
                PuiButton(
                  key: Key('platform.action.$i'),
                  label: f.actions[i],
                  ghost: i > 0,
                  onPressed: () async {
                    final act = live[f.actions[i]];
                    if (act == null) {
                      showDemoDialog(context, f.actions[i]);
                      return;
                    }
                    final messenger = ScaffoldMessenger.maybeOf(context);
                    final msg = await act();
                    messenger?.showSnackBar(
                      SnackBar(
                        content: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(msg),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
