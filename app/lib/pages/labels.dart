import 'package:material_ui/material_ui.dart';

import '../presets/presets.dart';

IconData templateIcon(String id) => Presets.templateIconFor(id);

/// The wizard's steps, in order: the one place that says how many steps a
/// build takes. The wizard draws them and the home page counts them.
const List<String> wizardSteps = [
  'القالب',
  'المكوّنات',
  'الألوان',
  'الاسم',
  'المراجعة',
];

String arabicDigits(Object n) {
  const d = '٠١٢٣٤٥٦٧٨٩';
  return n.toString().split('').map((c) {
    final i = int.tryParse(c);
    return i == null ? c : d[i];
  }).join();
}

String timeLabel(int ms) {
  final diff = DateTime.now().difference(
    DateTime.fromMillisecondsSinceEpoch(ms),
  );
  if (diff.inSeconds < 60) return 'الآن';
  if (diff.inMinutes < 60) return 'منذ ${arabicDigits(diff.inMinutes)} دقيقة';
  if (diff.inHours < 24) return 'منذ ${arabicDigits(diff.inHours)} ساعة';
  return 'منذ ${arabicDigits(diff.inDays)} يوم';
}

/// One-line message at the bottom of the screen, right to left.
void showToast(BuildContext context, String msg) {
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(
      content: Directionality(
        textDirection: TextDirection.rtl,
        child: Text(msg),
      ),
    ),
  );
}
