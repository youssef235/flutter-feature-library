import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a platform preview inside a modern phone frame when the page is
/// wide (a desktop browser), and full screen when it is phone-sized.
///
/// [wide] is the preview as its own app inside the frame, so every screen it
/// opens, with its dialogs and snackbars, stays inside the frame. [narrow] is
/// the preview on the page itself.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({
    super.key,
    required this.narrow,
    required this.wide,
    required this.onClose,
  });

  /// Pages at least this wide get the frame.
  static const double minWidth = 700;

  /// Frame screen size, a modern phone (logical px).
  static const double screenWidth = 390;
  static const double screenHeight = 844;
  static const double _bezel = 10;
  static const double _topBar = 30;

  final Widget Function() narrow;
  final Widget Function() wide;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < minWidth) return narrow();
        // Room for the close button above the frame.
        final availableHeight = (c.maxHeight - 76).clamp(420.0, 1200.0);
        final scale = (availableHeight / (screenHeight + 2 * _bezel)).clamp(
          0.5,
          1.0,
        );
        final screen = const Size(screenWidth, screenHeight);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Material(
            color: const Color(0xFF0B0E1A),
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 12),
                      child: TextButton.icon(
                        key: const Key('preview.close'),
                        onPressed: onClose,
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: const Text('إغلاق المعاينة'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFE5E7EB),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: (screen.width + 2 * _bezel) * scale,
                      height: (screen.height + 2 * _bezel) * scale,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: PhoneDevice(screen: screen, child: wide()),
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

/// The phone body (bezel, notch, status strip) around [child]. Shared by the
/// full-page frame and the side-by-side preview.
class PhoneDevice extends StatelessWidget {
  const PhoneDevice({super.key, required this.screen, required this.child});

  final Size screen;
  final Widget child;

  static const double _bezel = PhoneFrame._bezel;
  static const double _topBar = PhoneFrame._topBar;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Container(
      key: const Key('preview.phoneFrame'),
      width: screen.width + 2 * _bezel,
      height: screen.height + 2 * _bezel,
      decoration: BoxDecoration(
        color: const Color(0xFF111318),
        borderRadius: BorderRadius.circular(56),
        border: Border.all(color: const Color(0xFF2B2F3A), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 40,
            offset: Offset(0, 20),
          ),
        ],
      ),
      padding: const EdgeInsets.all(_bezel),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(46),
        child: SizedBox(
          width: screen.width,
          height: screen.height,
          child: MediaQuery(
            data: mq.copyWith(
              size: screen,
              // The status strip below is already padded, so screens inside
              // see no extra top inset.
              padding: EdgeInsets.zero,
              viewPadding: EdgeInsets.zero,
              viewInsets: EdgeInsets.zero,
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    color: Midnight.bg,
                    padding: const EdgeInsets.only(top: _topBar),
                    child: child,
                  ),
                ),
                // Dynamic island.
                Positioned(
                  top: 9,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      width: 104,
                      height: 24,
                      decoration: BoxDecoration(
                        color: const Color(0xFF000000),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
