import 'package:app_core/app_core.dart';
import 'package:feature_admin/feature_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('the editor names its fields in the app language', () {
    // The owner picks Arabic or English per app; these labels used to be Arabic
    // constants an English app drew as they were.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    final en = AdminConfig.defaultCollections;
    expect(en.first.label, 'Store sections');
    expect(en.first.fields.first.label, 'Name');
    final products = en.firstWhere((c) => c.id == 'products');
    expect(products.label, 'Store products');
    expect(
      products.fields.map((f) => f.label),
      containsAll(['Section', 'Price', 'The price before the discount']),
    );
    for (final c in en) {
      for (final f in c.fields) {
        expect(
          RegExp(r'[\u0600-\u06FF]').hasMatch(f.label),
          isFalse,
          reason: '${c.id}/${f.key} still reads ${f.label}',
        );
      }
    }

    AppMoney.apply(languageCode: 'ar');
    final ar = AdminConfig.defaultCollections;
    expect(ar.first.label, 'أقسام المتجر');
    expect(ar.first.fields.first.label, 'الاسم');
  });

  test('a host that passes its own collections keeps them', () {
    final mine = [AdminConfig.defaultCollections.first];
    final config = AdminConfig(collections: mine);
    expect(config.collections, same(mine));
  });

  test('the collections keep their ids and field keys', () {
    // The ids and keys are the backend's contract; only the words change.
    final ids = AdminConfig.defaultCollections.map((c) => c.id).toList();
    expect(ids, [
      'store-categories',
      'products',
      'restaurants',
      'menu-categories',
      'menu-items',
      'specialties',
      'specialists',
      'venues',
    ]);
    expect(AdminConfig.defaultCollections.first.fields.first.key, 'name');
  });

  testWidgets('the editor screens read English', (t) async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    final repo = FakeAdminRepository();
    const config = AdminConfig();
    final collection = config.collections.first;

    await t.pumpWidget(
      MaterialApp(
        home: AdminCollectionsScreen(
          appId: 'a1',
          repository: repo,
          config: config,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Manage the content'), findsOneWidget);
    expect(find.text('إدارة المحتوى'), findsNothing);

    await t.pumpWidget(
      MaterialApp(
        home: AdminRecordsScreen(
          appId: 'a1',
          repository: repo,
          config: config,
          collection: collection,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('No items yet. Press + to add one.'), findsOneWidget);

    // The form's own words: add, required fields, save.
    await t.pumpWidget(
      MaterialApp(
        home: AdminFormScreen(
          appId: 'a1',
          repository: repo,
          config: config,
          collection: collection,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('إضافة'), findsNothing);
  });

  test('the editor and the admin API answer in the app language', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    final en = AdminStrings.forAppLanguage;
    for (final word in [
      en.add,
      en.edit,
      en.save,
      en.saving,
      en.imageUrlHint,
      en.uploading,
      en.uploadImage,
      en.choicesLoadFailed,
      en.retry,
      en.deleteItemTitle,
      en.cancel,
      en.delete,
      en.itemsLoadFailed,
      en.noItems,
      en.manageContent,
      en.manageContentHint,
      en.requiredFields,
      en.signInFirst,
      en.notAllowed,
      en.itemNotFound,
      en.imageTooBigOneMb,
      en.uploadUnavailable,
      en.uploadNoUrl,
    ]) {
      expect(
        RegExp(r'[\u0600-\u06FF]').hasMatch(word),
        isFalse,
        reason: 'still Arabic in English: $word',
      );
    }
    expect(
      en.deleteItemBody('Shoes'),
      '\"Shoes\" will be removed from the app.',
    );
  });
}
