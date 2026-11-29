import 'package:banna_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

/// In a preview the HTTP client carries the au_ preview token, so settings,
/// notifications and profile (the core group) must load with the au_ preview
/// user id, not the Owner platform id (that PUT /settings/{owner} was a 403).
void main() {
  const owner = 'da80df55-3d59-4db5-888e-5bb07b0f51f3';
  const preview = 'au_preview_user';

  test('in preview the core group loads with the au_ preview user id', () {
    expect(groupUserId('core', preview, owner), preview);
    expect(groupUserId('store', preview, owner), preview);
  });

  test('outside a preview every group uses the signed-in user id', () {
    expect(groupUserId('core', null, owner), owner);
    expect(groupUserId('store', null, owner), owner);
  });
}
