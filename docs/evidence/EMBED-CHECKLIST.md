# Embed checklist (preview iframe)

Any PR that touches the embed (`app/lib/shell/embed_*.dart`, `inline_preview.dart`, the
`/preview-embed/` route handling in `app/lib/main.dart`, `app/web/_headers`) must run
these 6 checks on production or staging before it is claimed done. Record each as
`live-verified` or `NOT verified` in Section 6 of `docs/AGENT_TASKS.md`.
Web only. Use the production origin: the Worker answers CORS 403 to other origins.

1. **Owner stays signed in.** Sign in on the platform, open an app details page, wait for the
   phone to load. The platform is dark, the phone is light, and the owner is still signed in
   after a reload of the details page. No token is passed to the iframe.
2. **A 401 inside the iframe does not sign the owner out.** Make the iframe's own API call
   answer 401 (or 403) and confirm the platform session is unchanged.
3. **Failure and retry.** When the iframe's session start fails, the panel shows the Arabic
   message with a short reason and an in-panel retry button. It never shows template data in
   place of the real one for a template that needs a session (store).
4. **Every preview template renders.** `/#/preview-embed/tpl-store`, `tpl-restaurant`,
   `tpl-bookings` each render (no blank page) with the "template demo data" notice. An id that
   is not `tpl-*` (for example an owner app id) shows "المعاينة دي مش متاحة".
5. **Layout.** At >=1100px the phone is beside the details. Below 1100px it is stacked under
   the details card.
6. **The preview shows the app's own look.** An app whose colors step was saved (dark mode,
   orange primary, warm card) shows those colors in the phone, not the template's. The look
   travels in the URL as `m` (light/dark) and `p`,`s`,`c`,`b` (`RRGGBB`); anything else in
   those keys is dropped and the template look is used.
7. **Lazy load.** The iframe is not requested before its panel is visible (Network tab), and
   there is one session per visit, no polling.

Known limit: until P2-H, restaurant and bookings embeds use template demo data and have no
API session (Architect ruling, D16). Nothing in them places a real order.
