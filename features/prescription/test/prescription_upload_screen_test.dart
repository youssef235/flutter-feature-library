import 'dart:typed_data';

import 'package:feature_prescription/src/data/repositories/fake_prescription_repository.dart';
import 'package:feature_prescription/src/presentation/cubit/prescription_cubit.dart';
import 'package:feature_prescription/src/presentation/screens/prescription_upload_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the customer sends one image and reads that it arrived', (
    tester,
  ) async {
    final repo = FakePrescriptionRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: PrescriptionUploadScreen(
          repository: repo,
          userId: 'u1',
          number: 'SO-1043',
          pick: () async => PickedPrescription(
            bytes: Uint8List.fromList([1, 2, 3]),
            filename: 'script.jpg',
            contentType: 'image/jpeg',
          ),
        ),
      ),
    );
    // The screen reads the order's prescription before it offers the picker.
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('prescription.pick')));
    await tester.pumpAndSettle();

    // The screen asks the route first: an order that already carries a
    // prescription opens on «وصلت», not on a blank invitation.
    expect(repo.calls, ['customerImage:SO-1043', 'upload:SO-1043']);
    expect(find.byKey(const Key('prescription.sent')), findsOneWidget);
  });

  testWidgets('a file that is not an image never reaches the server', (
    tester,
  ) async {
    final repo = FakePrescriptionRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: PrescriptionUploadScreen(
          repository: repo,
          userId: 'u1',
          number: 'SO-1043',
          pick: () async => PickedPrescription(
            bytes: Uint8List.fromList([1, 2, 3]),
            filename: 'script.pdf',
            contentType: 'application/pdf',
          ),
        ),
      ),
    );
    // The screen reads the order's prescription before it offers the picker.
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('prescription.pick')));
    await tester.pumpAndSettle();

    expect(repo.calls.where((c) => c.startsWith('upload')), isEmpty);
    expect(find.byKey(const Key('prescription.error')), findsOneWidget);
  });

  test('the size limit is checked before the upload', () {
    final big = List<int>.filled(PrescriptionCubit.maxBytes + 1, 7);
    expect(PrescriptionCubit.reject(big, 'image/jpeg'), isNotNull);
    expect(PrescriptionCubit.reject(const [1], 'image/jpeg'), isNull);
    expect(PrescriptionCubit.reject(const [], 'image/jpeg'), isNotNull);
  });
}
