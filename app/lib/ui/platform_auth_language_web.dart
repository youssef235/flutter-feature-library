import 'package:web/web.dart' as web;

/// The tab's own store: a language picked on the sign-in page lasts for that
/// visit, not for the next one.
bool readEnglish(String key) =>
    web.window.sessionStorage.getItem(key) == 'true';

void writeEnglish(String key, bool english) =>
    web.window.sessionStorage.setItem(key, english ? 'true' : 'false');

/// Google's own button is drawn once per page load and keeps that drawing, so
/// a switch redraws the page rather than leaving its words in the old
/// language.
void reloadPage() => web.window.location.reload();

/// Google's own button reads the page's language from `<html lang>`, not from
/// the locale we hand it: on an English page it still drew its Arabic words
/// while the document said `ar`. Setting the document's language before the
/// button is drawn is what makes it English.
void setPageLanguage(bool english) =>
    web.document.documentElement?.setAttribute('lang', english ? 'en' : 'ar');
