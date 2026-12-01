import 'package:app_core/app_core.dart';

import 'connector.dart';

/// A connector's entry-route hook: when [featureId]'s entry route opens,
/// [ensure] runs.
final class EntryHook {
  const EntryHook(this.featureId, this.ensure);
  final String featureId;
  final void Function() ensure;
}

/// Runs a list of connectors without naming any of them: mounts those whose
/// `requires` are composed, loads a group's data by group id, and exposes the
/// entry-route hooks. Hosts build the list from the data table.
class ConnectorHost {
  ConnectorHost(this.connectors);

  final List<Connector> connectors;

  /// Mounts every connector whose `requires` are all in [featureIds].
  void mountAll(Set<String> featureIds) {
    for (final c in connectors) {
      if (featureIds.containsAll(c.requires)) c.mount();
    }
  }

  /// Loads group [group] for [uid]. False when no connector has that id.
  bool loadFor(String group, String uid) {
    for (final c in connectors) {
      if (c.id == group) {
        c.loadFor(uid);
        return true;
      }
    }
    return false;
  }

  /// Entry-route hooks of every connector that has one.
  List<EntryHook> get entryHooks => [
    for (final c in connectors)
      if (c.entryFeatureId != null)
        EntryHook(c.entryFeatureId!, c.ensureEntryLoaded),
  ];

  /// A session started: load the data of every connector whose `requires`
  /// are composed, then its entry route.
  void sessionStarted(String uid, Set<String> featureIds) {
    for (final c in connectors) {
      if (!featureIds.containsAll(c.requires)) continue;
      c.loadFor(uid);
      c.ensureEntryLoaded();
    }
  }
}

/// Connector ids whose wiring `main.dart` (the platform app) still does inline.
/// The platform app must not mount them from the data table too, or every
/// event would be handled twice. Generated apps mount them from the table.
const inlineGlueIds = <String>{'restaurant'};

/// [all] without the connectors the platform app wires inline.
List<Connector> withoutInlineGlue(List<Connector> all) => [
  for (final c in all)
    if (!inlineGlueIds.contains(c.id)) c,
];

/// The feature in [features] with id [id], or null.
FeatureModule? featureById(List<FeatureModule> features, String id) {
  for (final f in features) {
    if (f.id == id) return f;
  }
  return null;
}
