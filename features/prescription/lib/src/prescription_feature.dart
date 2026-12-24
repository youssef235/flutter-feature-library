import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'data/repositories/fake_prescription_repository.dart';
import 'domain/repositories/prescription_repository.dart';
import 'presentation/screens/prescription_upload_screen.dart';
import 'prescription_strings.dart';

/// What the host passes on the route: whose order, and whether a photo is
/// already there, so the screen says «وصلت» before a new one replaces it.
final class PrescriptionUploadArgs {
  const PrescriptionUploadArgs({
    required this.userId,
    required this.number,
    this.alreadySent = false,
  });

  final String userId;
  final String number;
  final bool alreadySent;
}

/// The `prescription` feature module: the customer's upload screen, opened
/// from an order. The image picker is the host's ([pick]) and so is the
/// order: the module never reads a path, a URL or a file.
final class PrescriptionFeature extends FeatureModule {
  PrescriptionFeature({this.pick, PrescriptionRepository? repository})
    : _repositoryOverride = repository;

  /// The picker a host hands over once at startup, for a host that builds
  /// its features from configuration (a generated app) and cannot pass it
  /// to the constructor. A constructor [pick] wins over this.
  static PrescriptionPicker? pickerOverride;

  /// The customer's route. Hosts wire the orders screen's prescription
  /// button to this path with a [PrescriptionUploadArgs] argument.
  static const String uploadRoute = PrescriptionUploadScreen.route;

  /// Picks one image; the host supplies it so the feature carries no
  /// picker plugin of its own. Null means the host has none: the route
  /// says so instead of drawing a button that cannot do anything.
  final PrescriptionPicker? pick;

  final PrescriptionRepository? _repositoryOverride;
  late final PrescriptionRepository _repository;

  @override
  String get id => 'prescription';

  @override
  String get title => 'Prescription';

  @override
  String get initialRoute => uploadRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakePrescriptionRepository();
  }

  @override
  Map<String, WidgetBuilder> get routes => {
    uploadRoute: (context) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is! PrescriptionUploadArgs) {
        return const PrescriptionMissingOrderScreen();
      }
      final picker = pick ?? pickerOverride;
      if (picker == null) return const PrescriptionNoPickerScreen();
      return PrescriptionUploadScreen(
        repository: _repository,
        userId: args.userId,
        number: args.number,
        pick: picker,
        alreadySent: args.alreadySent,
      );
    },
  };
}

/// Reached without an order (a typed address, a stale link): say so instead
/// of uploading a photo to an order that does not exist.
class PrescriptionMissingOrderScreen extends StatelessWidget {
  const PrescriptionMissingOrderScreen({super.key, this.strings});

  /// Null reads the app's own language.
  final PrescriptionStrings? strings;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? PrescriptionStrings.forAppLanguage;
    final t = MidnightType.body;
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: Padding(
        padding: const EdgeInsets.all(MidnightSpace.x4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              s.noOrderTitle,
              key: const Key('prescription.no-order'),
              style: MidnightType.section.copyWith(color: Midnight.ink),
            ),
            const SizedBox(height: MidnightSpace.x2),
            Text(
              s.noOrderBody,
              style: t.copyWith(color: Midnight.muted, height: 1.7),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reached when the host has no image picker (a build without one): say it
/// plainly rather than draw a button that does nothing.
class PrescriptionNoPickerScreen extends StatelessWidget {
  const PrescriptionNoPickerScreen({super.key, this.strings});

  /// Null reads the app's own language.
  final PrescriptionStrings? strings;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? PrescriptionStrings.forAppLanguage;
    final t = MidnightType.body;
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: Padding(
        padding: const EdgeInsets.all(MidnightSpace.x4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              s.noPickerTitle,
              key: const Key('prescription.no-picker'),
              style: MidnightType.section.copyWith(color: Midnight.ink),
            ),
            const SizedBox(height: MidnightSpace.x2),
            Text(
              s.noPickerBody,
              style: t.copyWith(color: Midnight.muted, height: 1.7),
            ),
          ],
        ),
      ),
    );
  }
}
