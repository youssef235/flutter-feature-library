import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'platform_login_page.dart';

/// Shown by the builder platform for an address that does not exist, instead
/// of a blank screen. Platform page: generated apps never use it.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: AppMoney.language.isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Theme(
        data: ThemeData(
          useMaterial3: true,
          fontFamily: PlatformPalette.font,
          colorScheme: const ColorScheme.light(primary: PlatformPalette.sky),
        ),
        child: Scaffold(
          body: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: PlatformSky())),
              SafeArea(
                child: Center(
                  child: Container(
                    key: const Key('notfound.card'),
                    margin: const EdgeInsets.all(20),
                    padding: const EdgeInsets.all(28),
                    constraints: const BoxConstraints(maxWidth: 420),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          '٤٠٤',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: PlatformPalette.sky,
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'هذه الصفحة غير موجودة',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: PlatformPalette.ink,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'الرابط ممكن يكون اتغير أو اتكتب غلط.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: PlatformPalette.body,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          key: const Key('notfound.back'),
                          onPressed: onBack,
                          style: FilledButton.styleFrom(
                            backgroundColor: PlatformPalette.lime,
                            foregroundColor: PlatformPalette.ink,
                            minimumSize: const Size.fromHeight(50),
                          ),
                          child: const Text('الرجوع للرئيسية'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
