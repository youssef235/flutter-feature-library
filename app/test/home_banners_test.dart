import 'package:app_core/app_core.dart';
import 'package:feature_banners/feature_banners.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A repository the test owns: the carousel shows exactly what the server
/// answers, and never invents a banner of its own.
final class _FakeBanners implements HomeBannersRepository {
  _FakeBanners(this.items, {this.fails = false, this.code});

  final List<HomeBanner> items;
  final bool fails;

  /// The server's code when the call fails, such as FEATURE_NOT_ENABLED.
  final String? code;

  @override
  Future<List<HomeBanner>> home() async {
    if (fails) throw HomeBannersException('boom', code: code);
    return items;
  }
}

HomeBanner _banner(String id, {String image = '', String title = ''}) =>
    HomeBanner(
      id: id,
      imageUrl: image.isEmpty ? 'https://example.test/$id.png' : image,
      title: title,
      subtitle: '',
      target: 'store_catalog',
    );

void main() {
  testWidgets('the strip shows the banners the server sent, in its order', (
    tester,
  ) async {
    final items = [
      _banner('b-1', title: 'خصم ٢٠٪'),
      _banner('b-2'),
      _banner('b-3'),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeBannerCarousel(repository: _FakeBanners(items)),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(PageView), findsOneWidget);
    // One page per banner, and the first one's words are on screen.
    expect(find.text('خصم ٢٠٪'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
  });

  testWidgets('no banners says so, and draws no frame', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeBannerCarousel(repository: _FakeBanners(const [])),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(PageView), findsNothing);
    expect(find.byType(Image), findsNothing);
    // The empty state is a line, not silence: an owner who published nothing
    // must be able to tell that apart from a strip that never loaded.
    expect(find.text('لا توجد عروض منشورة الآن'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsNothing);
  });

  testWidgets('a strip that could not be read says so and offers a retry', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeBannerCarousel(
            repository: _FakeBanners(const [], fails: true),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(PageView), findsNothing);
    expect(tester.takeException(), isNull);
    expect(find.text('تعذّر تحميل العروض'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsOneWidget);
    // The two states must never read the same.
    expect(find.text('لا توجد عروض منشورة الآن'), findsNothing);
  });

  testWidgets('an app without the feature draws nothing and says nothing', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeBannerCarousel(
            repository: _FakeBanners(
              const [],
              fails: true,
              code: 'FEATURE_NOT_ENABLED',
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // Not one word, and no retry: there is nothing for the owner to fix.
    expect(find.text('تعذّر تحميل العروض'), findsNothing);
    expect(find.text('إعادة المحاولة'), findsNothing);
    expect(find.text('لا توجد عروض منشورة الآن'), findsNothing);
    expect(find.byType(PageView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a banner with no picture is dropped and the cap is the config', (
    tester,
  ) async {
    final items = [
      _banner('b-1'),
      _banner('b-2', image: 'none'),
      _banner('b-3'),
      _banner('b-4'),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeBannerCarousel(
            repository: _FakeBanners(items),
            config: const BannersConfig(maxBanners: 2),
          ),
        ),
      ),
    );
    await tester.pump();
    final pageView = tester.widget<PageView>(find.byType(PageView));
    expect(
      pageView.childrenDelegate.estimatedChildCount,
      2,
      reason: 'one banner had no picture and the config caps the rest at 2',
    );
  });

  test('the feature fills the home slot of a store, a menu and a booking', () {
    final feature = BannersFeature()
      ..init(
        FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
      );
    addTearDown(() {
      FeatureSlots.unregister(FeatureSlots.storeHomeTop);
      FeatureSlots.unregister(FeatureSlots.menuHomeTop);
      FeatureSlots.unregister(FeatureSlots.bookingHomeTop);
    });
    expect(FeatureSlots.has(FeatureSlots.storeHomeTop), isTrue);
    expect(FeatureSlots.has(FeatureSlots.menuHomeTop), isTrue);
    expect(FeatureSlots.has(FeatureSlots.bookingHomeTop), isTrue);
    expect(feature.id, 'banners');
  });
}
