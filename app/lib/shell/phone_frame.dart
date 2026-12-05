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
  // The strip the home indicator lives in, so the app's own bottom bar is
  // never drawn under it or under the frame's rounded corner.
  static const double _bottomBar = 24;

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
  static const double _bottomBar = PhoneFrame._bottomBar;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final w = screen.width + 2 * _bezel;
    final h = screen.height + 2 * _bezel;
    Widget button(double top, double height, {required bool left}) =>
        Positioned(
          top: top,
          left: left ? -3 : null,
          right: left ? null : -3,
          child: Container(
            width: 4,
            height: height,
            decoration: BoxDecoration(
              color: const Color(0xFF3A3D46),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Side buttons: silent switch, volume up and down, power.
          button(110, 26, left: true),
          button(170, 56, left: true),
          button(240, 56, left: true),
          button(200, 84, left: false),
          Container(
            key: const Key('preview.phoneFrame'),
            width: w,
            height: h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF4A4E5A),
                  Color(0xFF22252D),
                  Color(0xFF3B3F4A),
                ],
              ),
              borderRadius: BorderRadius.circular(56),
              border: Border.all(color: const Color(0xFF5B606E), width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x99000000),
                  blurRadius: 40,
                  offset: Offset(0, 20),
                ),
              ],
            ),
            // The black glass edge between the metal and the screen.
            padding: const EdgeInsets.all(3),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF000000),
                borderRadius: BorderRadius.circular(53),
              ),
              padding: const EdgeInsets.all(_bezel - 3),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(44),
                child: SizedBox(
                  width: screen.width,
                  height: screen.height,
                  child: MediaQuery(
                    data: mq.copyWith(
                      size: screen,
                      // The status strip above and the home strip below are
                      // already padded, so screens inside see no extra inset.
                      padding: EdgeInsets.zero,
                      viewPadding: EdgeInsets.zero,
                      viewInsets: EdgeInsets.zero,
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Container(
                            color: Midnight.bg,
                            padding: const EdgeInsets.only(
                              top: _topBar,
                              bottom: _bottomBar,
                            ),
                            child: child,
                          ),
                        ),
                        // Status strip: time on one side, signal and battery
                        // on the other (sample values, drawn only).
                        const Positioned(
                          top: 11,
                          left: 26,
                          right: 26,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(
                                Icons.battery_5_bar,
                                size: 15,
                                color: Color(0xFF9AA0AE),
                              ),
                              SizedBox(width: 90),
                              Text(
                                '9:41',
                                style: TextStyle(
                                  color: Color(0xFF9AA0AE),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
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
                        // Home indicator, inside its own strip.
                        Positioned(
                          bottom: 9,
                          left: 0,
                          right: 0,
                          child: IgnorePointer(
                            child: Center(
                              child: Container(
                                width: 120,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: const Color(0x66808590),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
