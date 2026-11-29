import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'phone_frame.dart';

/// Lets the host (main.dart) say how a template's preview is built as an app
/// of its own, so a wide details page can show it next to its button.
class PreviewHost {
  PreviewHost._();

  /// Builds the preview app for a template id. Null until the host is built.
  static Widget Function(BuildContext context, String templateId)? inline;

  /// Pages at least this wide show the preview beside the details.
  static const double sideBySideMinWidth = 1100;
}

/// Open/close state of the side-by-side preview. [open] returns a future that
/// completes when the preview is closed, so the theme and session wrappers
/// restore exactly as they do for the full-page preview.
class InlinePreviewController extends ChangeNotifier {
  Completer<void>? _done;
  String? _templateId;

  bool get isOpen => _done != null;
  String? get templateId => _templateId;

  Future<void> open(String templateId) {
    final existing = _done;
    if (existing != null) return existing.future;
    final c = Completer<void>();
    _done = c;
    _templateId = templateId;
    notifyListeners();
    return c.future;
  }

  void close() {
    final c = _done;
    if (c == null) return;
    _done = null;
    _templateId = null;
    notifyListeners();
    c.complete();
  }

  /// Page is going away: finish the pending future (restores the theme)
  /// after this frame, without notifying a dead tree.
  void release() {
    final c = _done;
    _done = null;
    _templateId = null;
    if (c != null) scheduleMicrotask(c.complete);
  }
}

/// The phone with the preview app and a close button, beside the details.
class InlinePreviewPanel extends StatelessWidget {
  const InlinePreviewPanel({super.key, required this.controller});

  final InlinePreviewController controller;

  @override
  Widget build(BuildContext context) {
    final id = controller.templateId;
    final build = PreviewHost.inline;
    if (id == null || build == null) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, c) {
        final h = (c.maxHeight - 76).clamp(420.0, 1200.0);
        final scale = (h / (PhoneFrame.screenHeight + 20)).clamp(0.5, 1.0);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Material(
            key: const Key('preview.inline'),
            color: Midnight.bg,
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton.icon(
                      key: const Key('preview.close'),
                      onPressed: controller.close,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: const Text('إغلاق المعاينة'),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: (PhoneFrame.screenWidth + 20) * scale,
                      height: (PhoneFrame.screenHeight + 20) * scale,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: PhoneDevice(
                          screen: const Size(
                            PhoneFrame.screenWidth,
                            PhoneFrame.screenHeight,
                          ),
                          child: build(context, id),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
