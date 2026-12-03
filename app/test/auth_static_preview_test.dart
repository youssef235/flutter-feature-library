import 'package:app_core/app_core.dart';
import 'package:banna_app/ui/platform_auth_shell.dart';
import 'package:banna_app/ui/platform_login_page.dart';
import 'package:banna_app/ui/platform_register_page.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The picture on the auth pages used to be a running preview of the
/// restaurant template (it loaded data and showed "مطعم الشرق"). It is now a
/// static designed screen of the platform: nothing loads, nothing is tappable,
/// and no customer's name appears.
AuthFeature _auth() {
  final f = AuthFeature()
    ..init(
      FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
    );
  return f;
}

Future<void> _pumpWide(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: page));
  await tester.pump();
}

void main() {
  testWidgets('the sign-in screen shows the static preview, not a live app', (
    tester,
  ) async {
    final auth = _auth();
    await _pumpWide(tester, PlatformLoginPage(auth: auth));

    expect(find.byKey(AuthStaticPreview.previewKey), findsOneWidget);
    expect(find.textContaining('بَنّاء'), findsWidgets);
    expect(
      find.textContaining('مطعم الشرق'),
      findsNothing,
      reason: 'no customer name on the platform auth screens',
    );
    expect(
      find.byType(CircularProgressIndicator),
      findsNothing,
      reason: 'a picture never shows a loading spinner',
    );
  });

  testWidgets('the sign-up screen shows the same static preview', (
    tester,
  ) async {
    final auth = _auth();
    await _pumpWide(tester, PlatformRegisterPage(auth: auth));

    expect(find.byKey(AuthStaticPreview.previewKey), findsOneWidget);
    expect(find.textContaining('مطعم الشرق'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('the picture cannot be tapped', (tester) async {
    final auth = _auth();
    await _pumpWide(tester, PlatformLoginPage(auth: auth));

    final preview = find.byKey(AuthStaticPreview.previewKey);
    expect(preview, findsOneWidget);
    expect(
      find.ancestor(of: preview, matching: find.byType(IgnorePointer)),
      findsWidgets,
      reason: 'the preview is wrapped in an IgnorePointer',
    );

    // Tapping the middle of the phone frame changes nothing: the form is still
    // the same widget tree and no route was pushed.
    final before = tester.widget<MaterialApp>(find.byType(MaterialApp)).home;
    await tester.tapAt(tester.getCenter(preview));
    await tester.pump();
    final after = tester.widget<MaterialApp>(find.byType(MaterialApp)).home;
    expect(after, same(before));
  });

  testWidgets('the picture is the platform screen image, shown uncropped', (
    tester,
  ) async {
    final auth = _auth();
    await _pumpWide(tester, PlatformLoginPage(auth: auth));

    final img = find.descendant(
      of: find.byKey(AuthStaticPreview.previewKey),
      matching: find.byType(Image),
    );
    expect(img, findsOneWidget);
    final w = tester.widget<Image>(img);
    expect(w.fit, BoxFit.cover);
    expect(
      find.ancestor(of: img, matching: find.byType(AspectRatio)),
      findsOneWidget,
      reason: 'the frame keeps the picture ratio, so nothing is cropped',
    );
    final size = tester.getSize(find.byKey(AuthStaticPreview.previewKey));
    expect(
      size.width / size.height,
      closeTo(AuthStaticPreview.imageRatio, 0.01),
    );
  });
}
