import 'package:app_core/app_core.dart';
import 'package:feature_banners/feature_banners.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('an empty banner strip speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; these lines used to answer in
    // Arabic whatever that choice said.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeBannerCarousel(repository: EmptyHomeBannersRepository()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No offers published right now'), findsOneWidget);
    expect(find.text('لا توجد عروض منشورة الآن'), findsNothing);
  });

  test('the feature title and the back name follow the app language', () {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(BannersStrings.forAppLanguage.title, 'Banners');
    expect(BannersStrings.forAppLanguage.back, 'Back');
    expect(BannersStrings.forAppLanguage.retry, 'Try again');

    AppMoney.apply(languageCode: 'ar');
    expect(BannersStrings.forAppLanguage.title, 'بانرات');
    expect(BannersStrings.forAppLanguage.retry, 'إعادة المحاولة');
  });
}
