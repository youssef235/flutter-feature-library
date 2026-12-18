import 'package:flutter_test/flutter_test.dart';
import 'package:banna_app/apps_api.dart';

AppBuild _build(Map<String, dynamic> extra) => AppBuild.fromJson({
  'buildId': 'b1',
  'appId': 'a1',
  'status': 'FAILURE',
  ...extra,
});

void main() {
  test('the executor is a plain label, or nothing at all', () {
    expect(buildExecutorLabel(_build({'executor': 'CODEMAGIC'})), 'Codemagic');
    expect(buildExecutorLabel(_build({'executor': 'codemagic-ios'})), 'Codemagic');
    expect(buildExecutorLabel(_build({'executor': 'laptop'})), 'لابتوبك');
    expect(buildExecutorLabel(_build({'runner': 'local'})), 'لابتوبك');
    // No field: no row, never a guess.
    expect(buildExecutorLabel(_build({})), isNull);
    expect(buildExecutorLabel(_build({'executor': '   '})), isNull);
    // An unknown runner is shown as the server wrote it.
    expect(buildExecutorLabel(_build({'executor': 'hetzner-1'})), 'hetzner-1');
  });

  test('a refused dispatch reads in Arabic, and the real reason is kept', () {
    // This is what an iOS press actually produced: GitHub refusing the whole
    // dispatch because the abi it was handed is not one the workflow declares.
    final refused = _build({
      'failureCode': 'DISPATCH_FAILED',
      // One line, exactly as the server stored it.
      'failureMessage':
          r'''Could not start the build: HTTP 422: {"message":"Provided value 'ios' for input 'abi' not in the list of allowed values","documentation_url":"https://docs.github.com/rest/actions/workflows","status":"422"}''',
    });
    final text = buildFailureText(refused);
    expect(text, contains('422'));
    expect(containsArabic(text), isTrue);
    expect(text.contains('Could not start the build'), isFalse);
    expect(text.contains('documentation_url'), isFalse);
    // Nothing is lost: the machine's words stay reachable.
    expect(
      buildFailureDetail(refused),
      contains("not in the list of allowed values"),
    );
  });

  test('an iOS build failure never blames Gradle', () {
    // The wire field is `platform`; that is what the server sends.
    final ios = _build({'failureCode': 'BUILD_FAILED', 'platform': 'ios'});
    expect(buildFailureText(ios), contains('Xcode'));
    expect(buildFailureText(ios).contains('Gradle'), isFalse);
    final android = _build({'failureCode': 'BUILD_FAILED'});
    expect(buildFailureText(android), contains('Gradle'));
  });

  test('a reason already written in Arabic is the reason, and has no details',
      () {
    final ours = _build({
      'failureCode': 'DISPATCH_FAILED',
      'failureMessage': 'مفتاح التوقيع مش جاهز، والبناء وقف عنده.',
    });
    expect(buildFailureText(ours), 'مفتاح التوقيع مش جاهز، والبناء وقف عنده.');
    expect(buildFailureDetail(ours), isEmpty);
  });

  test('a status is only read from a dispatch message, never from a path', () {
    expect(dispatchHttpStatus('Could not start the build: HTTP 422: {}'), 422);
    expect(dispatchHttpStatus('Could not start the build: HTTP 500'), 500);
    // A number in a build path is not an HTTP status.
    expect(dispatchHttpStatus('Gradle failed in /build/422/x'), isNull);
    expect(dispatchHttpStatus('Everything broke'), isNull);
  });

  test('a failed build always says why, in words', () {
    expect(
      buildFailureText(_build({'failureMessage': 'الـGradle وقع على خطوة التوقيع'})),
      'الـGradle وقع على خطوة التوقيع',
    );
    expect(
      buildFailureText(_build({'failureCode': 'GRADLE_FAILED'})),
      contains('Gradle'),
    );
    expect(
      buildFailureText(_build({'failureCode': 'NO_SIGNING_KEY'})),
      contains('التوقيع'),
    );
    // An unknown code is named, not hidden.
    expect(
      buildFailureText(_build({'failureCode': 'WEIRD_THING'})),
      contains('WEIRD_THING'),
    );
    // Nothing at all still says something: no silent stop.
    final nothing = buildFailureText(_build({}));
    expect(nothing.trim(), isNotEmpty);
    expect(nothing, contains('السيرفر مبعتش سبب'));
  });
}
