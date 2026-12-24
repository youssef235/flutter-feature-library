import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/repositories/prescription_repository.dart';
import '../cubit/prescription_cubit.dart';
import '../../prescription_strings.dart';

/// One image the customer picked, already read into bytes: the feature never
/// touches a file path or a URL.
class PickedPrescription {
  const PickedPrescription({
    required this.bytes,
    required this.filename,
    required this.contentType,
  });

  final List<int> bytes;
  final String filename;
  final String contentType;
}

/// Picks one image. The host supplies it (a camera, a gallery, a file
/// dialog), so the feature carries no picker plugin of its own.
typedef PrescriptionPicker = Future<PickedPrescription?> Function();

/// The customer's screen: send a photo of the prescription for one order.
/// The image goes up as bytes over the authenticated route; nothing here can
/// build a URL for it.
class PrescriptionUploadScreen extends StatelessWidget {
  const PrescriptionUploadScreen({
    super.key,
    required this.repository,
    required this.userId,
    required this.number,
    required this.pick,
    this.alreadySent = false,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final PrescriptionStrings? strings;

  final PrescriptionRepository repository;
  final String userId;
  final String number;
  final PrescriptionPicker pick;
  final bool alreadySent;

  static const String route = '/order-prescription';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        PrescriptionCubit(
            repository: repository,
            userId: userId,
            number: number,
          )
          ..emit(PrescriptionUploadState(hasPrescription: alreadySent))
          // Ask the route itself: the flag on the order is not set, so the
          // screen used to open on the invitation even after a photo went.
          ..loadSent(),
    child: _PrescriptionUploadBody(
      number: number,
      pick: pick,
      s: strings ?? PrescriptionStrings.forAppLanguage,
    ),
  );
}

class _PrescriptionUploadBody extends StatelessWidget {
  const _PrescriptionUploadBody({
    required this.number,
    required this.pick,
    required this.s,
  });

  final String number;
  final PrescriptionPicker pick;
  final PrescriptionStrings s;

  @override
  Widget build(BuildContext context) {
    final t = MidnightType.body;
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: BlocBuilder<PrescriptionCubit, PrescriptionUploadState>(
        builder: (context, state) {
          final cubit = context.read<PrescriptionCubit>();
          return Padding(
            padding: const EdgeInsets.all(MidnightSpace.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s.uploadTitle,
                  style: MidnightType.section.copyWith(color: Midnight.ink),
                ),
                const SizedBox(height: MidnightSpace.x2),
                Text(
                  s.uploadBody(number),
                  style: t.copyWith(color: Midnight.muted, height: 1.7),
                ),
                const SizedBox(height: MidnightSpace.x4),
                if (state.hasPrescription)
                  Row(
                    key: const Key('prescription.sent'),
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Midnight.accent,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.sent,
                          style: t.copyWith(color: Midnight.ink),
                        ),
                      ),
                    ],
                  ),
                if (state.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: MidnightSpace.x3),
                    child: Text(
                      state.error!,
                      key: const Key('prescription.error'),
                      style: t.copyWith(color: Midnight.danger),
                    ),
                  ),
                if (state.busy)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: MidnightSpace.x3),
                    child: LinearProgressIndicator(minHeight: 2),
                  )
                else
                  FilledButton.icon(
                    key: const Key('prescription.pick'),
                    onPressed: () async {
                      final picked = await pick();
                      if (picked == null) return;
                      await cubit.upload(
                        bytes: picked.bytes,
                        filename: picked.filename,
                        contentType: picked.contentType,
                      );
                    },
                    icon: const Icon(Icons.upload_file, size: 18),
                    label: Text(
                      state.hasPrescription ? s.uploadAgain : s.uploadPhoto,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
