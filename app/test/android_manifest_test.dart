import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the release manifest asks for the INTERNET permission', () {
    // Debug and profile manifests add it by themselves; release does not, and
    // an APK without it cannot reach the backend (shows "can't connect").
    final main = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(main, contains('android.permission.INTERNET'));
  });
}
