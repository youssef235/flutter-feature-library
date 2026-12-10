/// Platform switches the owner asked for, kept as flags so the feature and
/// its code stay in the repo and can be turned back on in one line.
library;

/// Dark mode in generated apps.
///
/// The owner asked for it to be hidden from every surface on 2026-12-07
/// ("مش عايز الحاجات دي تظهر في الـAPK ولا السورس ولا المعاينة ولا من ضمن
/// الـfeatures اللي بنقدر نضيفها"), and to keep the code, not delete it. With
/// this false the `theme_mode` feature is not offered in the picker and is
/// dropped before an app is composed, so it reaches neither the preview, nor
/// the APK, nor the exported source.
const bool darkModeEnabled = false;

/// The in-app admin dashboard.
///
/// A generated app has no admin feature: the export drops `feature_admin`,
/// and content is managed from the platform's own dashboard per app
/// (store-admin / restaurant-admin / booking-admin). The owner decided on
/// 2026-12-10 that the dashboard is the only admin surface ("الداشبورد ويب
/// منفصل لكل تطبيق، وسطح إدارة تاني جوّه التطبيق هيكسر القرار ده"). With
/// this false the feature is not offered in the picker and never reaches a
/// composed app, so nobody picks a card that silently disappears.
const bool adminFeatureEnabled = false;
