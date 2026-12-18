import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:feature_banners/feature_banners.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final class _FixedBanners implements HomeBannersRepository {
  _FixedBanners(this.items, {this.fails = false});

  final List<HomeBanner> items;
  final bool fails;

  @override
  Future<List<HomeBanner>> home() async {
    if (fails) throw const HomeBannersException('boom');
    return items;
  }
}

const _url = 'https://example.test/banner.webp';

HomeBanner _banner() => const HomeBanner(
  id: 'b-1',
  imageUrl: _url,
  title: 'خصم ٢٥٪ على أول أوردر',
  subtitle: 'لحد آخر الأسبوع',
  target: 'menu',
);

final class _PictureHttpOverrides extends HttpOverrides {
  _PictureHttpOverrides(this.bytes);
  final List<int> bytes;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      _FakeHttpClient(bytes);
}

final class _FakeHttpClient implements HttpClient {
  _FakeHttpClient(this.bytes);
  final List<int> bytes;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _FakeRequest(bytes);

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _FakeRequest(bytes);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

final class _FakeRequest implements HttpClientRequest {
  _FakeRequest(this.bytes);
  final List<int> bytes;

  @override
  final HttpHeaders headers = _FakeHeaders();

  @override
  Future<HttpClientResponse> close() async => _FakeResponse(bytes);

  @override
  void add(List<int> data) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

final class _FakeHeaders implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

final class _FakeResponse implements HttpClientResponse {
  _FakeResponse(this.bytes);
  final List<int> bytes;

  @override
  int get statusCode => 200;

  @override
  int get contentLength => bytes.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(bytes).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Future<void> _loadFonts() async {
  Future<void> load(String family, String path) async {
    final bytes = await File(path).readAsBytes();
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  }

  await load('NotoSansArabic', '../../app/assets/fonts/NotoSansArabic.ttf');
  final sdk =
      Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/flutter';
  await load(
    'MaterialIcons',
    '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
}

Future<void> _shoot(
  WidgetTester tester,
  Widget child,
  String path, {
  String? precache,
}) async {
  tester.view.physicalSize = const Size(400, 300);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(fontFamily: 'NotoSansArabic'),
      home: Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: RepaintBoundary(key: const Key('shot'), child: child),
        ),
      ),
    ),
  );
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
  if (precache != null) {
    // The picture is a network image: it only lands when the load runs in real
    // async time, so precache it here and pump again before the capture.
    await tester.runAsync(() async {
      await precacheImage(
        NetworkImage(precache),
        tester.element(find.byKey(const Key('shot'))),
      );
    });
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
  }
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('shot')),
    );
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await File(path).writeAsBytes(data!.buffer.asUint8List());
  });
}

void main() {
  final shots = Platform.environment['SHOTS'] == '1';
  // This file is a screenshot harness, not a test suite: without SHOTS=1 it
  // renders nothing at all. When it is a package's only file here, `flutter
  // test` finds no tests and exits 79 ("No tests were found"), which is how
  // main went red on 2026-12-18. The placeholder keeps the suite non-empty and
  // says how to run the real thing; the pictures themselves are produced with
  // `SHOTS=1 flutter test features/banners/test`.
  test(
    'banner strip screenshots are generated on demand',
    () => expect(shots, isTrue),
    skip: shots ? false : 'set SHOTS=1 to render the strip screenshots',
  );
  if (!shots) return;

  testWidgets('strip with a real picture', (tester) async {
    await tester.runAsync(_loadFonts);
    final bytes = await tester.runAsync(
      () => File('../../app/assets/templates/restaurant.webp').readAsBytes(),
    );
    HttpOverrides.global = _PictureHttpOverrides(bytes!);
    await _shoot(
      tester,
      HomeBannerCarousel(repository: _FixedBanners([_banner()])),
      '/tmp/shots/strip_banner.png',
      precache: _url,
    );
  });

  testWidgets('strip with nothing published', (tester) async {
    await tester.runAsync(_loadFonts);
    await _shoot(
      tester,
      HomeBannerCarousel(repository: _FixedBanners(const [])),
      '/tmp/shots/strip_empty.png',
    );
  });

  testWidgets('strip that could not load', (tester) async {
    await tester.runAsync(_loadFonts);
    await _shoot(
      tester,
      HomeBannerCarousel(repository: _FixedBanners(const [], fails: true)),
      '/tmp/shots/strip_failed.png',
    );
  });
}
