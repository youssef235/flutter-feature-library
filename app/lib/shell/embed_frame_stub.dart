import 'package:material_ui/material_ui.dart';

/// Not a browser: the embedded preview is an iframe, so there is none.
Widget buildEmbedFrame(
  String templateId,
  int attempt,
  void Function(String event) onEvent, {
  List<String>? features,
  Map<String, String> look = const {},
  String? appId,
  bool authPreview = false,
}) => const Center(
  child: Padding(
    padding: EdgeInsets.all(24),
    child: Text(
      'المعاينة المضمّنة متاحة في المتصفح فقط',
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
    ),
  ),
);

/// Tells the parent page that the preview is ready or failed. No parent.
void notifyParent(String event) {}
