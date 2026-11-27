import 'package:feature_admin/feature_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final collection = AdminConfig.defaultCollections.first;
  late FakeAdminRepository repo;

  setUp(() => repo = FakeAdminRepository());

  test('load shows records, retry recovers after a failure', () async {
    await repo.save(
      'a1',
      collection.id,
      const AdminRecord(values: {'name': 'أحذية'}),
    );
    repo.failNext = true;
    final cubit = AdminCubit(
      repository: repo,
      appId: 'a1',
      collection: collection,
    );
    await cubit.load();
    expect(cubit.state.status, AdminStatus.failure);
    expect(cubit.state.errorMessage, isNotNull);
    await cubit.retry();
    expect(cubit.state.status, AdminStatus.ready);
    expect(cubit.state.records.single.text('name'), 'أحذية');
  });

  test('content is scoped per app', () async {
    await repo.save(
      'a1',
      collection.id,
      const AdminRecord(values: {'name': 'x'}),
    );
    final other = AdminCubit(
      repository: repo,
      appId: 'a2',
      collection: collection,
    );
    await other.load();
    expect(other.state.records, isEmpty);
  });

  test('delete removes the record', () async {
    final r = await repo.save(
      'a1',
      collection.id,
      const AdminRecord(values: {'name': 'x'}),
    );
    final cubit = AdminCubit(
      repository: repo,
      appId: 'a1',
      collection: collection,
    );
    await cubit.load();
    await cubit.delete(r.id!);
    expect(cubit.state.records, isEmpty);
    expect(cubit.state.deletingId, isNull);
  });

  test('failed delete keeps the record and shows the message', () async {
    final r = await repo.save(
      'a1',
      collection.id,
      const AdminRecord(values: {'name': 'x'}),
    );
    final cubit = AdminCubit(
      repository: repo,
      appId: 'a1',
      collection: collection,
    );
    await cubit.load();
    repo.failNext = true;
    await cubit.delete(r.id!);
    expect(cubit.state.records, hasLength(1));
    expect(cubit.state.errorMessage, isNotNull);
  });

  test('form blocks save while a required field is empty', () async {
    final form = AdminFormCubit(
      repository: repo,
      appId: 'a1',
      collection: collection,
    );
    await form.save();
    expect(form.state.saved, isNull);
    expect(form.state.missing, contains('name'));
  });

  test('form creates then updates; cleared icon is sent as null', () async {
    final form = AdminFormCubit(
      repository: repo,
      appId: 'a1',
      collection: collection,
    );
    form.setValue('name', 'ملابس');
    form.setValue('iconKey', 'clothes');
    await form.save();
    final created = form.state.saved!;
    expect(created.id, isNotNull);
    final edit = AdminFormCubit(
      repository: repo,
      appId: 'a1',
      collection: collection,
      initial: created,
    );
    edit.setValue('iconKey', '');
    await edit.save();
    final list = await repo.list('a1', collection.id);
    expect(list, hasLength(1));
    expect(list.single.values['iconKey'], isNull);
  });

  test('upload puts the returned url in the image field', () async {
    final form = AdminFormCubit(
      repository: repo,
      appId: 'a1',
      collection: collection,
    );
    await form.uploadImage(
      const AdminPickedImage(filename: 'p.png', bytes: [1, 2]),
      'imageUrl',
    );
    expect(form.state.record.text('imageUrl'), contains('p.png'));
    repo.failNext = true;
    await form.uploadImage(
      const AdminPickedImage(filename: 'q.png', bytes: [1]),
      'imageUrl',
    );
    expect(form.state.errorMessage, isNotNull);
    expect(form.state.record.text('imageUrl'), contains('p.png'));
  });
}
