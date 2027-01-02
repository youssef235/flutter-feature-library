import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../feature_settings_catalog.dart';
import '../../feature_settings_values.dart';
import 'shell.dart';

/// إعدادات الميزات: every feature the app carries, with the settings its own
/// manifest declares, and the value the app runs on.
///
/// The list is not written here: it comes from `assets/features/settings.json`,
/// which `tools/gen_feature_settings.py` writes from the feature manifests, so
/// a feature that gains a setting shows up here without this file changing,
/// and a feature the app does not carry never appears. A pick saves on the app
/// (`settings.featureSettings`): the preview reads it at once and the next
/// build bakes it into the app, the same way the colours and the currency
/// already travel.
class DashFeatureSettingsPage extends StatefulWidget {
  const DashFeatureSettingsPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  @override
  State<DashFeatureSettingsPage> createState() => _DashFeatureSettingsPageState();
}

class _DashFeatureSettingsPageState extends State<DashFeatureSettingsPage> {
  /// Between the cards, and between the two columns of a wide row.
  static const _gap = 16.0;
  List<FeatureSettingsGroup>? _groups;
  FeatureValues _values = FeatureValues.empty;
  String? _saving;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _read();
    _load();
  }

  @override
  void didUpdateWidget(covariant DashFeatureSettingsPage old) {
    super.didUpdateWidget(old);
    if (old.app.id != widget.app.id) {
      _read();
      _load();
    }
  }

  void _read() {
    _values = FeatureValues.fromSettings(widget.app.settings['featureSettings']);
  }

  Future<void> _load() async {
    FeatureSettingsCatalog catalog;
    try {
      catalog = await FeatureSettingsCatalog.load();
    } catch (_) {
      catalog = FeatureSettingsCatalog.empty;
    }
    if (!mounted) return;
    setState(() => _groups = catalog.forFeatures(widget.app.components));
  }

  /// What the app runs on for one setting: the owner's pick, else the default
  /// the manifest declares.
  String _valueOf(FeatureSettingsGroup group, FeatureSetting setting) {
    final chosen = _values.value(group.id, setting.key);
    if (chosen != null && setting.option(chosen) != null) return chosen;
    return setting.defaultValue;
  }

  Future<void> _pick(
    FeatureSettingsGroup group,
    FeatureSetting setting,
    String value,
  ) async {
    if (!setting.customerEditable) return;
    final key = '${group.id}.${setting.key}';
    final before = _values;
    setState(() {
      _saving = key;
      _saved = false;
      _values = _values.merge(
        FeatureValues({
          group.id: {setting.key: value},
        }),
      );
    });
    try {
      await widget.store.setFeatureSetting(
        widget.app.id,
        group.id,
        setting.key,
        // The manifest's default is the same as choosing nothing: storing it
        // would pin a value the platform could later improve.
        value == setting.defaultValue ? null : value,
      );
      if (!mounted) return;
      _read();
      setState(() {
        _saving = null;
        _saved = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _values = before;
        _saving = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر حفظ الإعداد، جرّب مجددًا.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final groups = _groups;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('إعدادات الميزات', style: t.a(19, FontWeight.w700)),
            ),
            if (_saving != null)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (_saved)
              Text(
                'اتحفظ',
                key: const Key('featureSettings.saved'),
                style: t.p(11.5, FontWeight.w600, t.muted),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'كل ميزة في التطبيق والقيم التي تعمل بها. ما تغيّره هنا يُحفظ '
          'على التطبيق، ويظهر في المعاينة، ويصل إلى البناء القادم.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 18),
        if (groups == null)
          const Center(child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(),
          ))
        else if (groups.isEmpty)
          _Empty(t: t)
        else
          LayoutBuilder(
            builder: (context, constraints) {
              // Cards are as wide as their content needs and share the row:
              // two columns on a wide dashboard, one on a phone. A stack of
              // full-width cards left a feature with one setting looking like
              // a mostly empty page.
              final twoUp = constraints.maxWidth >= 860;
              final width = twoUp
                  ? (constraints.maxWidth - _gap) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: _gap,
                runSpacing: _gap,
                children: [
                  for (final group in groups)
                    SizedBox(
                      width: width,
                      child: _FeaturePanel(
                        t: t,
                        group: group,
                        valueOf: (s) => _valueOf(group, s),
                        savingKey: _saving,
                        onPick: (s, v) => _pick(group, s, v),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.t});

  final Dash t;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: t.panel,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: t.line),
    ),
    child: Text(
      'لا توجد ميزة في هذا التطبيق تعلن إعدادات.',
      style: t.p(12, FontWeight.w500, t.muted),
    ),
  );
}

class _FeaturePanel extends StatelessWidget {
  const _FeaturePanel({
    required this.t,
    required this.group,
    required this.valueOf,
    required this.savingKey,
    required this.onPick,
  });

  final Dash t;
  final FeatureSettingsGroup group;
  final String Function(FeatureSetting) valueOf;
  final String? savingKey;
  final void Function(FeatureSetting, String) onPick;

  @override
  Widget build(BuildContext context) => Container(
    key: Key('featureSettings.group.${group.id}'),
    padding: const EdgeInsets.fromLTRB(16, 15, 16, 4),
    decoration: BoxDecoration(
      color: t.panel,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: t.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The owner's word for the feature, never the internal id: the id is a
        // build detail and an owner reading their own dashboard has no use for
        // "store_catalog".
        Text(group.ar, style: t.p(13, FontWeight.w700)),
        const SizedBox(height: 12),
        for (final setting in group.settings)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _SettingRow(
              t: t,
              group: group.id,
              setting: setting,
              value: valueOf(setting),
              busy: savingKey == '${group.id}.${setting.key}',
              onPick: (v) => onPick(setting, v),
            ),
          ),
      ],
    ),
  );
}


class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.t,
    required this.group,
    required this.setting,
    required this.value,
    required this.busy,
    required this.onPick,
  });

  final Dash t;
  final String group;
  final FeatureSetting setting;
  final String value;
  final bool busy;
  final void Function(String) onPick;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(setting.ar, style: t.p(11.5, FontWeight.w600)),
      const SizedBox(height: 7),
      Wrap(
        spacing: 7,
        runSpacing: 7,
        children: [
          for (final option in setting.options)
            _Chip(
              key: Key('featureSettings.$group.${setting.key}.${option.value}'),
              t: t,
              label: option.ar,
              selected: option.value == value,
              enabled: setting.customerEditable && !busy,
              onTap: () => onPick(option.value),
            ),
        ],
      ),
      // The note belongs to the row it explains, under its own chips, not
      // floating at the far end of the card.
      if (!setting.customerEditable)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'مقفول من المنصة',
            style: t.p(10, FontWeight.w500, t.muted),
          ),
        ),
    ],
  );
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.t,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final Dash t;
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: enabled && !selected ? onTap : null,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: selected ? t.accent : t.field,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: selected ? t.accent : t.line),
      ),
      child: Text(
        label,
        style: t.p(
          11.5,
          selected ? FontWeight.w700 : FontWeight.w500,
          selected
              ? (t.light ? const Color(0xFFFFFFFF) : t.bg)
              : (enabled ? t.ink : t.muted),
        ),
      ),
    ),
  );
}
