import 'dart:async';

import 'package:feature_admin/feature_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A repository whose create answers only when the test says so.
class _Slow implements StoreAdminRepository {
  final inner = FakeStoreAdminRepository();
  final gate = Completer<void>();
  int creates = 0;

  @override
  Future<StoreAdminCategory> createCategory(
    String appId,
    StoreAdminCategoryInput input,
  ) async {
    creates++;
    await gate.future;
    return inner.createCategory(appId, input);
  }

  @override
  Future<List<StoreAdminCategory>> categories(String appId) =>
      inner.categories(appId);
  @override
  Future<StoreAdminCategory> updateCategory(
    String appId,
    String id,
    StoreAdminCategoryInput input,
  ) => inner.updateCategory(appId, id, input);
  @override
  Future<void> deleteCategory(String appId, String id) =>
      inner.deleteCategory(appId, id);
  @override
  Future<List<StoreAdminProduct>> products(String appId) =>
      inner.products(appId);
  @override
  Future<StoreAdminProduct> createProduct(
    String appId,
    StoreAdminProductInput input,
  ) => inner.createProduct(appId, input);
  @override
  Future<StoreAdminProduct> updateProduct(
    String appId,
    String id,
    StoreAdminProductInput input,
  ) => inner.updateProduct(appId, id, input);
  @override
  Future<void> deleteProduct(String appId, String id) =>
      inner.deleteProduct(appId, id);
  @override
  Future<String> uploadImage(String appId, AdminPickedImage image) =>
      inner.uploadImage(appId, image);
  @override
  Future<List<StoreAdminOrder>> orders(String appId) => inner.orders(appId);
  @override
  Future<StoreAdminOrder> setOrderStatus(
    String appId,
    String orderId,
    StoreOrderStatus status,
  ) => inner.setOrderStatus(appId, orderId, status);
}

void main() {
  testWidgets('a slow save shows بيتحفظ… and a second press adds nothing', (
    t,
  ) async {
    final r = _Slow();
    await t.pumpWidget(
      MaterialApp(home: StoreAdminScreen.create(repository: r, appId: 'a')),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('add-category')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('cat-name')), 'شنط');
    await t.tap(find.byKey(const Key('save-category')));
    await t.pump();
    expect(find.text('بيتحفظ…'), findsOneWidget);
    await t.tap(find.byKey(const Key('save-category')), warnIfMissed: false);
    await t.pump();
    expect(r.creates, 1);
    r.gate.complete();
    await t.pumpAndSettle();
    expect(r.creates, 1);
    expect(find.text('بيتحفظ…'), findsNothing);
    expect(find.text('شنط'), findsOneWidget);
  });
}
