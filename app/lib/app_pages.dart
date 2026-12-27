import 'ui/pui.dart';

import 'package:material_ui/material_ui.dart';

import 'pages/page_frame.dart';

export 'pages/details_page.dart';
export 'pages/preview_widgets.dart';

export 'pages/labels.dart';
export 'pages/wizard/new_app_wizard.dart';




// ───────────────────────── wizard ─────────────────────────


class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  static const _faq = [
    (
      'كيف أبدأ تطبيقًا جديدًا؟',
      'اضغط «+ تطبيق جديد»، اختار قالب، اكتب الاسم، حدّد المكوّنات وراجع. التطبيق بيتحفظ على حسابك، وبعدها تضغط «ابدأ البناء» من صفحته وتتابع حالة البناء.',
    ),
    (
      'ما هي المكوّنات؟',
      'كل مكوّن ميزة جاهزة ومختبرة (سلة، دفع، حجز…). بتركّبها في تطبيقك وبتتجرّب من صفحة «المكوّنات».',
    ),
    (
      'أقدر أعدّل تطبيق بعد ما يتبني؟',
      'نعم. من صفحة التطبيق اختر «تعديل المكوّنات» أو «إعادة التسمية».',
    ),
    (
      'إمتى أنزّل ملف الـ APK؟',
      'اضغط «ابدأ البناء» من صفحة التطبيق. البناء بياخد كام دقيقة، ولما يكتمل يظهر زر «تحميل APK» وتنزّل الملف مباشرة.',
    ),
    (
      'بياناتي محفوظة فين؟',
      'تطبيقاتك وحسابك محفوظان على السيرفر، فتجدها عند تسجيل الدخول من أي جهاز. والتطبيقات التي كانت محفوظة على جهازك سابقًا تُرفع إلى حسابك تلقائيًا.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      title: 'المساعدة',
      subtitle: 'إجابات سريعة على أكتر الأسئلة',
      children: [
        for (final q in _faq) ...[_Faq(q.$1, q.$2), const SizedBox(height: 10)],
      ],
    );
  }
}

class _Faq extends StatefulWidget {
  const _Faq(this.q, this.a);

  final String q;
  final String a;

  @override
  State<_Faq> createState() => _FaqState();
}

class _FaqState extends State<_Faq> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => PuiCard(
    radius: 16,
    padding: const EdgeInsets.all(16),
    onTap: () => setState(() => _open = !_open),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.q,
                style: TextStyle(
                  color: Pui.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Icon(
              _open ? Icons.expand_less : Icons.expand_more,
              color: Pui.muted,
            ),
          ],
        ),
        if (_open) ...[
          const SizedBox(height: 10),
          Text(
            widget.a,
            style: TextStyle(color: Pui.muted, fontSize: 13, height: 1.6),
          ),
        ],
      ],
    ),
  );
}
