import 'package:app_core/app_core.dart';
import 'package:feature_admin/feature_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _cat = StoreAdminCategory(id: 'scat-a', name: 'أحذية');

final class _MpApi implements ApiClient, MultipartApiClient {
  String? path, field, filename, contentType;
  List<int>? bytes;
  Map<String, dynamic> reply = {
    'id': 'm1',
    'url': 'https://cdn.example/a.png',
    'bytes': 3,
  };
  ApiException? error;

  @override
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required String field,
    required String filename,
    required List<int> bytes,
    required String contentType,
    Map<String, String>? fields,
  }) async {
    this.path = path;
    this.field = field;
    this.filename = filename;
    this.bytes = bytes;
    this.contentType = contentType;
    final e = error;
    if (e != null) throw e;
    return reply;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Future<AdminPickedImage?> _pick() async =>
    const AdminPickedImage(filename: 'shoe.png', bytes: [1, 2, 3]);

void main() {
  test('real repo posts the file to the platform media endpoint', () async {
    final api = _MpApi();
    final url = await SpringBootStoreAdminRepository(apiClient: api)
        .uploadImage(
          'app 1',
          const AdminPickedImage(filename: 'a.PNG', bytes: [9]),
        );
    expect(url, 'https://cdn.example/a.png');
    expect(api.path, 'media/upload');
    expect(api.field, 'file');
    expect(api.contentType, 'image/png');
    expect(api.bytes, [9]);
  });

  test('missing url in the reply is a clear failure', () async {
    final api = _MpApi()..reply = {};
    expect(
      SpringBootStoreAdminRepository(
        apiClient: api,
      ).uploadImage('a', const AdminPickedImage(filename: 'a.jpg', bytes: [1])),
      throwsA(isA<StoreAdminException>()),
    );
  });

  testWidgets('product dialog: upload fills the URL, saved with the product', (
    t,
  ) async {
    final repo = FakeStoreAdminRepository(categories: [_cat]);
    t.view.physicalSize = const Size(800, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: StoreAdminScreen.create(
          repository: repo,
          appId: 'app1',
          imagePicker: _pick,
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('المنتجات'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('add-product')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('prod-name')), 'حذاء');
    await t.enterText(find.byKey(const Key('prod-price')), '100');
    await t.tap(find.byKey(const Key('prod-image-upload')));
    await t.pumpAndSettle();
    expect(repo.uploaded, ['shoe.png']);
    final field = t.widget<TextField>(find.byKey(const Key('prod-image')));
    expect(field.controller!.text, startsWith('https://media.example/app1/'));
    await t.tap(find.byKey(const Key('save-product')));
    await t.pumpAndSettle();
    final saved = (await repo.products('app1')).single;
    expect(saved.imageUrl, startsWith('https://media.example/app1/'));
  });

  testWidgets('upload failure shows a message and keeps the dialog', (t) async {
    final repo = FakeStoreAdminRepository(categories: [_cat]);
    t.view.physicalSize = const Size(800, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: StoreAdminScreen.create(
          repository: repo,
          appId: 'app1',
          imagePicker: _pick,
        ),
      ),
    );
    await t.pumpAndSettle();
    // load already consumed nothing: re-arm after load.
    repo.failNext = const StoreAdminException('SERVER', 'السيرفر وقع.');
    await t.tap(find.byKey(const Key('add-category')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('cat-image-upload')));
    await t.pumpAndSettle();
    expect(find.text('السيرفر وقع.'), findsOneWidget);
    expect(find.byKey(const Key('save-category')), findsOneWidget);
  });

  testWidgets('without a picker there is no upload button', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: StoreAdminScreen.create(
          repository: FakeStoreAdminRepository(categories: [_cat]),
          appId: 'app1',
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('add-category')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('cat-image-upload')), findsNothing);
  });

  test('server error codes become Arabic messages', () async {
    for (final entry in {
      'MEDIA_TYPE_UNSUPPORTED': 'نوع الصورة غير مدعوم',
      'MEDIA_TOO_LARGE': 'أكبر من 5 ميجا',
      'MEDIA_EMPTY': 'الملف فاضي',
    }.entries) {
      final api = _MpApi()
        ..error = ApiException('x', statusCode: 400, code: entry.key);
      await expectLater(
        SpringBootStoreAdminRepository(apiClient: api).uploadImage(
          'a',
          const AdminPickedImage(filename: 'a.png', bytes: [1]),
        ),
        throwsA(
          isA<StoreAdminException>().having(
            (e) => e.message,
            'message',
            contains(entry.value),
          ),
        ),
      );
    }
  });

  testWidgets('a wrong file type is refused before any upload', (t) async {
    final repo = FakeStoreAdminRepository(categories: [_cat]);
    t.view.physicalSize = const Size(800, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: StoreAdminScreen.create(
          repository: repo,
          appId: 'app1',
          imagePicker: () async =>
              const AdminPickedImage(filename: 'notes.txt', bytes: [1, 2]),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('add-category')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('cat-image-upload')));
    await t.pumpAndSettle();
    expect(repo.uploaded, isEmpty);
    expect(find.textContaining('نوع الصورة غير مدعوم'), findsOneWidget);
  });

  testWidgets('a file over 5 MB is refused before any upload', (t) async {
    final repo = FakeStoreAdminRepository(categories: [_cat]);
    t.view.physicalSize = const Size(800, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: StoreAdminScreen.create(
          repository: repo,
          appId: 'app1',
          imagePicker: () async => AdminPickedImage(
            filename: 'big.png',
            bytes: List<int>.filled(5 * 1024 * 1024 + 1, 0),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('add-category')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('cat-image-upload')));
    await t.pumpAndSettle();
    expect(repo.uploaded, isEmpty);
    expect(find.textContaining('أكبر من 5 ميجا'), findsOneWidget);
  });
}
