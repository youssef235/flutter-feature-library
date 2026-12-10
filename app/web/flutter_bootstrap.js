// The Flutter loader, with one thing added: where fallback fonts come from.
//
// The engine downloads a font for any character none of the app's own families
// can draw, and by default it asks Google: `fontFallbackBaseUrl` defaults to
// 'https://fonts.gstatic.com/s/'. That is a third-party request on first load
// for a screen that draws a symbol we did not ship.
//
// Here the base points at our own origin, and app/web/_redirects maps every
// family path the engine can ask for to a file in app/web/fallback/pack/, with
// a catch-all so an unknown family still gets a font instead of a 404.
//
// {{flutter_js}} and {{flutter_build_config}} are substituted by
// `flutter build web`; they carry the engine and the entrypoint name (which is
// content-hashed, so it must not be written by hand).
{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  config: {
    fontFallbackBaseUrl: '/fallback/',
  },
});
