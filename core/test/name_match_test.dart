import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a Latin word is a whole word of the name', () {
    expect(saysWord('Classic Burger', ['برجر', 'burger']), isTrue);
    expect(saysWord('Burger-XXL', ['burger']), isTrue);
    // «Chocolate» carries «cola» inside it; a cake is not a drink.
    expect(saysWord('Chocolate Cake', ['cola']), isFalse);
    expect(saysWord('Cola 330ml', ['cola']), isTrue);
  });

  test('an Arabic word is looked for inside the name', () {
    // Arabic writes the article on the word.
    expect(saysWord('البرجر الكلاسيك', ['برجر']), isTrue);
    expect(saysWord('برجر كلاسيك', ['برجر']), isTrue);
    expect(saysWord('شاورما دجاج', ['برجر']), isFalse);
  });
}
