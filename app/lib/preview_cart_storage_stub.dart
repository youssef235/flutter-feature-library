/// Nothing to store on a platform without the host's own store: a preview
/// cart there is the in-memory fake and nothing else.
String? readPreviewCart(String key) => null;

void writePreviewCart(String key, String json) {}
