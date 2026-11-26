import '../../domain/entities/order_rating.dart';

/// Wire shape of `/api/v1/ratings/{userId}`, mirrored field-for-field
/// with the backend's RatingResponse (camelCase).
final class RatingDto {
  const RatingDto._(this.rating);

  final OrderRating rating;

  /// Wraps a rating for serialization (the submit body).
  factory RatingDto.of(OrderRating rating) => RatingDto._(rating);

  factory RatingDto.fromJson(Map<String, dynamic> json) =>
      RatingDto._(OrderRating(
        orderId: json['orderId'] as int,
        foodRating: json['foodRating'] as int,
        tags: [
          for (final t in json['tags'] as List<dynamic>) t as String,
        ],
        note: json['note'] as String?,
        courierRating: json['courierRating'] as int,
        tipAmount: (json['tipAmount'] as num).toDouble(),
      ));

  Map<String, dynamic> toJson() => {
        'orderId': rating.orderId,
        'foodRating': rating.foodRating,
        'tags': rating.tags,
        'note': rating.note,
        'courierRating': rating.courierRating,
        'tipAmount': rating.tipAmount,
      };
}
