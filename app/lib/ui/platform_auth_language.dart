import 'platform_auth_language_stub.dart'
    if (dart.library.js_interop) 'platform_auth_language_web.dart'
    as impl;

/// Where the sign-in pages keep the language the person picked, and the way
/// they redraw themselves when it changes.
///
/// Google's own button is drawn once per page load in the language it was
/// given, and it keeps that drawing: switching the page to English left
/// Google's Arabic words in place. The page reloads on a switch, in the
/// language just picked, so Google draws its button in that language.
abstract interface class PlatformAuthLanguagePort {
  bool read();
  void write(bool english);
  void reload();

  /// Tells the page which language it is in, for Google's own button, which
  /// reads the document's `lang` and ignores the locale we pass.
  void apply(bool english);
}

/// The store the pages use. A test swaps it to watch the write and the reload
/// without a browser.
PlatformAuthLanguagePort platformAuthLanguage = _WebPort();

final class _WebPort implements PlatformAuthLanguagePort {
  static const _key = 'banna.platformAuth.english';

  @override
  bool read() => impl.readEnglish(_key);

  @override
  void write(bool english) => impl.writeEnglish(_key, english);

  @override
  void reload() => impl.reloadPage();

  @override
  void apply(bool english) => impl.setPageLanguage(english);
}
