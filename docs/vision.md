# Vision: why بَنّاء exists

بَنّاء (Banna) is a multi-tenant platform that produces real, usable apps for
the local market, not demos. A non-technical owner of a restaurant, a shop or
a booking business picks a template, picks the components they need, sets
their colors, and gets an app whose content they control from a dashboard.

## What "real" means here

- The app talks to a real backend and shows real data. If a capability is not
  built, the screen says "قريبًا". No copy claims something is paid, built or
  live when it is not.
- Every screen is checked on the deployed site at phone size, with real taps,
  before it counts as done.
- A generated app is a practical product: its features fit together. A store
  has a catalog and a cart before it has checkout. A booking app lets the
  customer choose a specialist. There is no sign-up without sign-in.

## Governing rules

1. **Content comes from the server.** Names, icons, images, categories and
   prices are backend data controlled from the dashboard. Nothing is
   hardcoded in a feature. A feature is complete only with frontend, backend
   and dashboard.
2. **Mandatory dependencies.** Features that cannot work alone declare what
   they need in `docs/feature-dependencies.json`. The platform adds or
   rejects missing ones at build time (`FEATURE_DEPENDENCY_MISSING`). Real
   customization lives in the sub-parts (notifications on/off, search bar).
3. **Features stay independent in code.** They never import each other; the
   host wires events (README rule 11).
4. **User experience gets the same care as features, backend and tests.**
   Responsive, web-first, Arabic RTL, easy for a non-technical owner. The
   design PNGs are the reference.
5. **Precision over speed.** One or two correct things beat many sloppy ones.
   No marketing language.
6. **Hardening first.** No new templates or websites until the base is
   verified on the owner's phone.

## Business frame

Subscription SaaS with tiers; source-code delivery is a separate expensive
tier. Exact prices are not fixed. See PROJECT_CONTEXT.md for the decided
business model and the "strong MVP" bar, and ROADMAP.md for review criteria.

## Where things are

README.md (rules), PROJECT_CONTEXT.md (current state), PROGRESS.md (tracker),
TESTS.md (test record), docs/flows.md (user flows), docs/pitfalls.md (what
went wrong and how it is avoided), docs/feature-dependencies.md.
