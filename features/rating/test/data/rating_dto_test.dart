import 'package:feature_rating/src/data/dto/rating_dto.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mirrors the backend RatingResponse field-for-field (camelCase).
void main() {
  group('RatingDto', () {
    test('round-trips the submit body and response', () {
      final rating = RatingDto.fromJson(const {
        'orderId': 1039,
        'foodRating': 5,
        'tags': ['الأكل طازج', 'وصل ساخن'],
        'note': 'الطلب كان ممتاز',
        'courierRating': 5,
        'tipAmount': 10.0,
      }).rating;

      expect(rating.orderId, 1039);
      expect(rating.tags, ['الأكل طازج', 'وصل ساخن']);
      expect(rating.tipAmount, 10);

      expect(RatingDto.of(rating).toJson(), {
        'orderId': 1039,
        'foodRating': 5,
        'tags': ['الأكل طازج', 'وصل ساخن'],
        'note': 'الطلب كان ممتاز',
        'courierRating': 5,
        'tipAmount': 10.0,
      });
    });
    test('leaves the courier rating out when there was no courier', () {
      final rating = RatingDto.fromJson(const {
        'orderId': 13,
        'foodRating': 5,
        'tags': <String>[],
        'note': null,
        'tipAmount': 0,
      }).rating;

      expect(rating.courierRating, 0);
      expect(RatingDto.of(rating).toJson().containsKey('courierRating'), isFalse);
      expect(RatingDto.of(rating).toJson()['foodRating'], 5);
    });
  });
}
