/// What the manifest's `settings` block lets the host choose.
final class BannersConfig {
  const BannersConfig({
    this.maxBanners = 10,
    this.autoPlay = false,
    this.intervalSeconds = 4,
  });

  /// How many banners the strip shows at most.
  final int maxBanners;

  /// Whether the strip moves on its own.
  final bool autoPlay;

  /// Seconds a banner stays before the next one when [autoPlay] is on.
  final int intervalSeconds;

  /// The manifest's settings, read from an app's stored values. Same as
  /// [fromSettings]; the name every feature's config shares, so the host can
  /// feed them all the same way.
  factory BannersConfig.fromMap(Map<String, String> settings) =>
      BannersConfig.fromSettings(settings);

  /// The same defaults, read from an app's stored settings.
  factory BannersConfig.fromSettings(Map<String, String> settings) =>
      BannersConfig(
        maxBanners: int.tryParse(settings['max_banners'] ?? '') ?? 10,
        autoPlay: (settings['auto_play'] ?? 'off') == 'on',
        intervalSeconds: int.tryParse(settings['interval_seconds'] ?? '') ?? 4,
      );
}
