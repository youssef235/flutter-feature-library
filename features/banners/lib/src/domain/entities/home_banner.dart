/// One banner as `GET /api/v1/app-banners/home` returns it, in display order.
final class HomeBanner {
  const HomeBanner({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.target,
  });

  final String id;
  final String imageUrl;
  final String title;
  final String subtitle;

  /// Which screen a tap opens: `store_catalog`, `menu` or `bookables`.
  final String target;
}
