import 'package:flutter_test/flutter_test.dart';
import 'package:banna_app/ui/dash/menu_admin_pages.dart';
import 'package:banna_app/restaurant_admin_api.dart';

MenuItem _item(String id, String name, double price) => MenuItem(
  id: id,
  categoryId: 'cat-1',
  name: name,
  description: '',
  price: price,
  imageUrl: '',
  badge: '',
  calories: null,
);

void main() {
  test('the menu keeps one order whatever the server sent', () {
    // The server answers in update order, so the same two dishes arrived in
    // both orders after a price edit.
    final first = sortedMenuItems([
      _item('i1', 'بطاطس', 35),
      _item('i2', 'برجر كلاسيك', 95),
    ]);
    final second = sortedMenuItems([
      _item('i2', 'برجر كلاسيك', 95),
      _item('i1', 'بطاطس', 35),
    ]);

    expect(first.map((e) => e.id), ['i2', 'i1']);
    expect(second.map((e) => e.id), ['i2', 'i1']);
  });

  test('a price change does not move a dish to another row', () {
    final before = sortedMenuItems([
      _item('i1', 'بطاطس', 35),
      _item('i2', 'برجر كلاسيك', 95),
      _item('i3', 'سلطة', 50),
    ]);
    final after = sortedMenuItems([
      _item('i2', 'برجر كلاسيك', 96),
      _item('i3', 'سلطة', 50),
      _item('i1', 'بطاطس', 35),
    ]);

    expect(after.map((e) => e.id), before.map((e) => e.id));
  });
}
