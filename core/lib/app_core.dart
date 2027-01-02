/// Shared foundation for every feature package in this repo.
///
/// Features may depend on `app_core` and nothing else outside their own
/// package. Cross-feature communication happens exclusively through the
/// contracts declared here: [EventBus] events and [FeatureModule] routes.
library;

export 'src/theme/app_colors.dart';
export 'src/theme/app_spacing.dart';
export 'src/theme/app_frame.dart';
export 'src/theme/app_theme.dart';
export 'src/networking/api_client.dart';
export 'src/networking/server_messages.dart';
export 'src/storage/key_value_store.dart';
export 'src/events/event_bus.dart';
export 'src/navigation/feature_module.dart';
export 'src/navigation/feature_slots.dart';
export 'src/push/push_device_registrar.dart';
export 'src/navigation/available_routes.dart';
export 'src/navigation/embedded_in_shell.dart';
export 'src/refresh/app_refresh.dart';
export 'src/navigation/shell_home.dart';
export 'src/format/bidi.dart';
export 'src/format/platform_status.dart';
export 'src/format/platform_text.dart';
export 'src/theme/midnight.dart';
export 'src/theme/error_retry.dart';
export 'src/theme/friendly_error.dart';
export 'src/theme/empty_state.dart';
export 'src/theme/semantic_colors.dart';
export 'src/theme/content_media.dart';
export 'src/theme/app_icons.dart';
export 'src/resolver/resolver.dart';
export 'src/format/app_money.dart';
export 'src/format/name_match.dart';
