import 'preview_cart_storage_stub.dart'
    if (dart.library.js_interop) 'preview_cart_storage_web.dart'
    as impl;

/// Where a template preview keeps its cart between visits: the host's own
/// store, under the same sample customer the rest of the preview writes with,
/// so a cart survives a refresh instead of vanishing with the page.
const previewCartStorageKey = 'flutter.preview:store:cart.preview-customer';

String? readPreviewCart() => impl.readPreviewCart(previewCartStorageKey);

void writePreviewCart(String json) =>
    impl.writePreviewCart(previewCartStorageKey, json);
