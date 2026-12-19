import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'data/repositories/fake_prescription_repository.dart';
import 'domain/repositories/prescription_repository.dart';
import 'presentation/screens/prescription_upload_screen.dart';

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
  PrescriptionFeature({required this.pick, PrescriptionRepository? repository})
    : _repositoryOverride = repository;

  /// The customer's route. Hosts wire the orders screen's prescription
  /// button to this path with a [PrescriptionUploadArgs] argument.
  static const String uploadRoute = PrescriptionUploadScreen.route;

  /// Picks one image; the host supplies it so the feature carries no
  /// picker plugin of its own.
  final PrescriptionPicker pick;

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
      return PrescriptionUploadScreen(
        repository: _repository,
        userId: args.userId,
        number: args.number,
        pick: pick,
        alreadySent: args.alreadySent,
      );
    },
  };
}

/// Reached without an order (a typed address, a stale link): say so instead
/// of uploading a photo to an order that does not exist.
class PrescriptionMissingOrderScreen extends StatelessWidget {
  const PrescriptionMissingOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
              'افتح الشاشة من الطلب',
              key: const Key('prescription.no-order'),
              style: MidnightType.section.copyWith(color: Midnight.ink),
            ),
            const SizedBox(height: MidnightSpace.x2),
            Text(
              'صورة الروشتة بتترفع من جوه الطلب نفسه، '
              'علشان تتربط بالطلب الصح.',
              style: t.copyWith(color: Midnight.muted, height: 1.7),
            ),
          ],
        ),
      ),
    );
  }
}
