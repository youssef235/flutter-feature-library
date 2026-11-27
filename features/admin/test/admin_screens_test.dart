import 'package:feature_admin/feature_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late FakeAdminRepository repo;
  const config = AdminConfig();
  final categories = config.collections.first;

  setUp(() => repo = FakeAdminRepository());

  Future<void> pumpRecords(WidgetTester t) => t.pumpWidget(
    MaterialApp(
      home: AdminRecordsScreen(
        appId: 'a1',
        repository: repo,
        config: config,
        collection: categories,
      ),
    ),
  );

  testWidgets('empty collection shows the empty state', (t) async {
    await pumpRecords(t);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('admin.empty')), findsOneWidget);
  });

  testWidgets('failed load shows an error with retry that recovers', (t) async {
    await repo.save(
      'a1',
      categories.id,
      const AdminRecord(values: {'name': 'أحذية'}),
    );
    repo.failNext = true;
    await pumpRecords(t);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('error-retry')), findsOneWidget);
    await t.tap(find.byKey(const Key('error-retry')));
    await t.pumpAndSettle();
    expect(find.text('أحذية'), findsOneWidget);
  });

  testWidgets('add flow: required name, pick icon, save, list refreshes', (
    t,
  ) async {
    t.view.physicalSize = const Size(800, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await pumpRecords(t);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('admin.add')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('admin.save')));
    await t.tap(find.byKey(const Key('admin.save')));
    await t.pumpAndSettle();
    expect(find.text('كمّل الحقول المطلوبة.'), findsOneWidget);
    await t.enterText(find.byKey(const Key('admin.field.name')), 'ساعات');
    await t.ensureVisible(find.byKey(const Key('admin.icon.watch')));
    await t.tap(find.byKey(const Key('admin.icon.watch')));
    await t.ensureVisible(find.byKey(const Key('admin.save')));
    await t.tap(find.byKey(const Key('admin.save')));
    await t.pumpAndSettle();
    expect(find.text('ساعات'), findsOneWidget);
    final saved = (await repo.list('a1', categories.id)).single;
    expect(saved.text('iconKey'), 'watch');
  });

  testWidgets('delete asks for confirmation first', (t) async {
    final r = await repo.save(
      'a1',
      categories.id,
      const AdminRecord(values: {'name': 'شنط'}),
    );
    await pumpRecords(t);
    await t.pumpAndSettle();
    await t.tap(find.byKey(Key('admin.delete.${r.id}')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('admin.delete.cancel')));
    await t.pumpAndSettle();
    expect(find.text('شنط'), findsOneWidget);
    await t.tap(find.byKey(Key('admin.delete.${r.id}')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('admin.delete.confirm')));
    await t.pumpAndSettle();
    expect(find.text('شنط'), findsNothing);
  });

  testWidgets('upload button only appears when the host gives a picker', (
    t,
  ) async {
    t.view.physicalSize = const Size(800, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> pumpForm(AdminImagePicker? p) => t.pumpWidget(
      MaterialApp(
        home: AdminFormScreen(
          appId: 'a1',
          repository: repo,
          config: config,
          collection: categories,
          pickImage: p,
        ),
      ),
    );
    await pumpForm(null);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('admin.upload')), findsNothing);
    await pumpForm(() async => null);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('admin.upload')), findsOneWidget);
  });

  testWidgets('reference field lists the target records and stores its id', (
    t,
  ) async {
    t.view.physicalSize = const Size(800, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final cat = await repo.save(
      'a1',
      'store-categories',
      const AdminRecord(values: {'name': 'أحذية'}),
    );
    final products = config.collections.firstWhere((c) => c.id == 'products');
    await t.pumpWidget(
      MaterialApp(
        home: AdminFormScreen(
          appId: 'a1',
          repository: repo,
          config: config,
          collection: products,
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('admin.field.categoryId')));
    await t.tap(find.byKey(const Key('admin.field.categoryId')));
    await t.pumpAndSettle();
    await t.tap(find.text('أحذية').last);
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('admin.field.name')), 'سنيكرز');
    await t.enterText(find.byKey(const Key('admin.field.price')), '199.5');
    await t.ensureVisible(find.byKey(const Key('admin.save')));
    await t.tap(find.byKey(const Key('admin.save')));
    await t.pumpAndSettle();
    final saved = (await repo.list('a1', 'products')).single;
    expect(saved.text('categoryId'), cat.id);
    expect(saved.values['price'], 199.5);
  });

  testWidgets('the content notice shows when configured', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: AdminCollectionsScreen(
          appId: 'a1',
          repository: repo,
          config: const AdminConfig(contentNotice: 'المحتوى مشترك'),
        ),
      ),
    );
    expect(find.byKey(const Key('admin.notice')), findsOneWidget);
  });
}
