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
