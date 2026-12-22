import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme_mode_config.dart';

/// Pure UI: three options, the callback does the work (rule 12).
class ThemeModeScreen extends StatelessWidget {
  const ThemeModeScreen({
    super.key,
    required this.mode,
    required this.onSelect,
  });

  final ValueListenable<AppearanceMode> mode;
  final void Function(AppearanceMode) onSelect;

  static const _labels = {
    AppearanceMode.light: ('فاتح', Icons.light_mode_outlined),
    AppearanceMode.dark: ('داكن', Icons.dark_mode_outlined),
    AppearanceMode.system: ('حسب الجهاز', Icons.phone_android_outlined),
  };

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المظهر'),
          centerTitle: true,
          // Flutter's own back button names itself «Back» in English, in an
          // app that speaks Arabic. Measured live: the theme page was the one
          // screen whose back control said «Back».
          leading: Navigator.of(context).canPop()
              ? IconButton(
                  tooltip: 'رجوع',
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).maybePop(),
                )
              : null,
        ),
        body: ValueListenableBuilder<AppearanceMode>(
          valueListenable: mode,
          builder: (context, current, _) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final m in AppearanceMode.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    key: Key('appearance_${m.name}'),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: m == current ? Midnight.action : Midnight.line,
                      ),
                    ),
                    leading: Icon(_labels[m]!.$2, color: Midnight.ink),
                    title: Text(
                      _labels[m]!.$1,
                      style: TextStyle(color: Midnight.ink),
                    ),
                    trailing: m == current
                        ? Icon(Icons.check_circle, color: Midnight.action)
                        : null,
                    onTap: () => onSelect(m),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
