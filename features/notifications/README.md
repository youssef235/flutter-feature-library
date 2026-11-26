# feature_notifications

Notifications feature module: the signed-in user's inbox, composable into
any host app. Arabic-first RTL UI per the design
(`design/shared-core/core-7-notifications.png`).

## Layers

- `domain/` - `AppNotification` entity, `NotificationsRepository` contract,
  `NotificationsException`. Pure Dart, no Flutter, no Spring.
- `data/` - `AppNotificationDto` (camelCase wire + envelope parsing),
  `FakeNotificationsRepository` (seeded Arabic sample inbox, read state
  persisted via KeyValueStore, zero-latency short-circuit for widget
  tests), `SpringBootNotificationsRepository`
  (`GET /api/v1/notifications/{userId}`,
  `POST .../read-all`).
- `presentation/` - `NotificationsCubit`/`NotificationsState`,
  `NotificationsScreen` + pure-UI widgets (rule 12) including
  `relativeTimeAr` / `groupByDay` display helpers.

## Configuration (rule 9)

`NotificationConfig` implements the `configuration` block of module.yaml:

| module.yaml key | values | default | effect |
| --- | --- | --- | --- |
| `grouping` | `by_day`, `flat` | `by_day` | day sections vs flat list |
| `mark_all_button` | `enabled`, `disabled` | `enabled` | "قراءة الكل" action visibility |

`NotificationConfig.fromMap` parses the engine's string map and rejects
values outside the declared options.

## Composition

- **provides:** `notification_inbox`
- **requires:** nothing - the host calls
  `NotificationsFeature.loadFor(userId)` on sign-in (same pattern as
  settings).
- **emits:** `UnreadNotificationsChanged(count)` after every load and
  mark-all-read; hosts use it for badges.

## Backend contract

Mirrors the Spring Boot `notifications` module in app-builder-backend:
`GET /api/v1/notifications/{userId}` and `POST
/api/v1/notifications/{userId}/read-all` both return
`{"notifications": [...]}` with camelCase entries
(`id`, `title`, `body`, `createdAt`, `read`). Errors are
`{"message": ...}`.
