import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../dashboard_customizer.dart';
import '../../pages/design_section.dart';
import '../../pages/money_section.dart';
import 'shell.dart';

/// إعدادات اللوحة: the two things the owner can really change today, the look
/// and the dashboard's own pages, plus what the app is. Both controls are the
/// widgets the app details page already uses, so there is one behaviour, not
/// two that drift.
class DashSettingsPage extends StatelessWidget {
  const DashSettingsPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  @override
  Widget build(BuildContext context) {
    final created = DateTime.fromMillisecondsSinceEpoch(
      app.createdAt,
    ).toLocal();
    final packageId = app.settings['packageId'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('إعدادات اللوحة', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'ما تغيّره هنا يُحفظ على التطبيق، ويظهر في المعاينة تحت فورًا، '
          'ويوصل للمتجر مع البناء الجاي.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 18),
        _Section(
          t: t,
          title: 'شكل التطبيق',
          note: 'اللون الأساسي والثانوي، لون الكروت والخلفية، والوضع فاتح أو غامق.',
          child: DesignSection(store: store, app: app),
        ),
        const SizedBox(height: 16),
        _Section(
          t: t,
          title: 'العملة واللغة',
          note: 'عملة التطبيق ولغته: كل سعر ورقم في التطبيق بيتكتب بيهم.',
          child: MoneySection(store: store, app: app),
        ),
        const SizedBox(height: 16),
        _Section(
          t: t,
          title: 'صفحات الداشبورد',
          note: 'ترتيب الصفحات وإخفاؤها والأسماء التي تظهر للفريق.',
          child: DashboardCustomizer(store: store, app: app),
        ),
        const SizedBox(height: 16),
        _Section(
          t: t,
          title: 'بيانات التطبيق',
          note: 'معلومات ثابتة لا تتغيّر من هنا.',
          child: Column(
            children: [
              _fact(t, 'الاسم', app.name),
              _fact(t, 'المعرّف', app.id),
              if (packageId is String && packageId.isNotEmpty)
                _fact(t, 'معرّف الحزمة', packageId),
              _fact(t, 'القالب', app.templateId),
              _fact(t, 'المكوّنات', dashDigits('${app.components.length}')),
              _fact(
                t,
                'أُنشئ في',
                dashDigits('${created.day}/${created.month}/${created.year}'),
                last: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fact(Dash t, String label, String value, {bool last = false}) =>
      Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: t.line)),
        ),
        child: Row(
          children: [
            Text(label, style: t.p(11.5, FontWeight.w500, t.muted)),
            const Spacer(),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.left,
                style: t.p(11.5, FontWeight.w600),
              ),
            ),
          ],
        ),
      );
}

class _Section extends StatelessWidget {
  const _Section({
    required this.t,
    required this.title,
    required this.note,
    required this.child,
  });

  final Dash t;
  final String title;
  final String note;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
    decoration: BoxDecoration(
      color: t.panel,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: t.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: t.p(12.5, FontWeight.w700)),
        const SizedBox(height: 4),
        Text(note, style: t.p(11, FontWeight.w500, t.muted)),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}
