import 'dart:typed_data';

import 'package:app_core/app_core.dart';
import 'package:feature_prescription/feature_prescription.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the upload screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said.
    addTearDown(AppMoney.reset);
    final repo = FakePrescriptionRepository();
    AppMoney.apply(languageCode: 'en');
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
          strings: PrescriptionStrings.en,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('The prescription photo'), findsOneWidget);
    expect(
      find.textContaining('Upload a clear photo of the prescription'),
      findsOneWidget,
    );
    expect(find.text('Upload the prescription photo'), findsOneWidget);
    for (final arabic in [
      'صورة الروشتة',
      'ارفع صورة الروشتة',
      'الروشتة وصلت للصيدلي.',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }

    await tester.tap(find.byKey(const Key('prescription.pick')));
    await tester.pumpAndSettle();
    expect(
      find.text('The prescription reached the pharmacist.'),
      findsOneWidget,
    );
    expect(find.text('Upload another photo'), findsOneWidget);
    expect(find.text('الروشتة وصلت للصيدلي.'), findsNothing);
  });

  testWidgets('the entry card speaks the app language', (tester) async {
    addTearDown(AppMoney.reset);
    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrescriptionEntryCard(
            orderNumber: 'SO-1043',
            onUpload: () {},
            strings: PrescriptionStrings.en,
          ),
        ),
      ),
    );
    expect(find.text('Upload a prescription'), findsOneWidget);
    expect(
      find.text(
        'Photograph the prescription and send it on your order, '
        'and the pharmacy prepares it.',
      ),
      findsOneWidget,
    );
    expect(find.text('Upload'), findsOneWidget);

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrescriptionEntryCard(
            onOpenOrders: () {},
            strings: PrescriptionStrings.en,
          ),
        ),
      ),
    );
    expect(
      find.text(
        'No order yet. Place one from the store first, '
        'then upload the prescription on it.',
      ),
      findsOneWidget,
    );
    expect(find.text('My orders'), findsOneWidget);
    for (final arabic in ['ارفع روشتة', 'ارفع', 'طلباتي']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  testWidgets('the two fallback screens speak the app language', (
    tester,
  ) async {
    addTearDown(AppMoney.reset);
    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      const MaterialApp(
        home: PrescriptionMissingOrderScreen(strings: PrescriptionStrings.en),
      ),
    );
    expect(find.text('Open this screen from the order'), findsOneWidget);
    expect(find.text('افتح الشاشة من الطلب'), findsNothing);

    AppMoney.apply(languageCode: 'en');
    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      const MaterialApp(
        home: PrescriptionNoPickerScreen(strings: PrescriptionStrings.en),
      ),
    );
    expect(
      find.text('Photo upload is not available in this build'),
      findsOneWidget,
    );
    expect(find.text('رفع الصور غير متاح في هذه النسخة'), findsNothing);
  });

  test('the refusals before sending speak the app language', () {
    addTearDown(AppMoney.reset);
    final s = PrescriptionStrings.en;
    expect(
      PrescriptionCubit.reject(const [1], 'text/plain', strings: s),
      s.fileType,
    );
    expect(
      PrescriptionCubit.reject(const [], 'image/png', strings: s),
      s.emptyFile,
    );
    expect(
      PrescriptionCubit.reject(
        List<int>.filled(PrescriptionCubit.maxBytes + 1, 0),
        'image/png',
        strings: s,
      ),
      s.tooBig,
    );
  });
}
