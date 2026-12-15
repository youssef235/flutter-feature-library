# R1 runbook (backend release). Not executed. No secrets here.

## Preconditions
- Architect opened gate R1 and the parent gave the explicit deploy signal.
- Branch mvp/sprint-1 reviewed (BE-1..8 VERIFIED); `mvn -q test` green (H2 only).
- Slots: the limit is 5 completed deploys per rolling 12h, account-wide. Before starting, count the deploys of the last 12h (SnapDeploy deployments list). Need >= 2 free: 1 for this release, 1 kept for rollback. If < 2 free, wait until one ages out. Never call restart (it burns a slot).
- JWT_SECRET check (no value printed): the live env must have the key JWT_SECRET set, with a strong value that is not the dev default. The backend now refuses to boot otherwise (JwtSecretGuard). Never set app.jwt.allow-dev-secret or app.appusers.allow-template-register in a deploy.
- Snapshot BEFORE the deploy: live env export (env PUT replaces all vars) + live DB export (tables are altered on boot).

## Before the merge (R1 step 0)
0. Store dispatch on the LATEST branch head: before merging into main, run one store build from the frontend repo's newest branch head with features `auth,store_catalog,store_cart,store_orders` (GitHub Actions, workflow_dispatch with that branch selected) and confirm the run starts and the APK builds. The backend itself dispatches with ref=main, so it cannot target a branch: this step is a manual dispatch, and E2E-3 through the backend stays valid only after the merge. Not run by the agent yet.

## Order of steps (Owner)
1. Repo app-builder-backend: reconcile origin/main with a92994e, merge mvp/sprint-1, push main.
2. Confirm the push triggers exactly ONE deploy of container f1059e25 (SnapDeploy).
3. Warm-up: the free tier sleeps and boot takes 63 to 105s. Poll /api/v1/health every 10s until {"status":"up"} (max 5 min). If the container is STOPPED, POST /start (no slot).
4. Run the smoke below. Only then release the frontend that calls the new API.

## Live smoke (placeholders; run after warm-up, repeat health once more)
B=https://<BACKEND_HOST>/api/v1
- GET $B/health -> {"status":"up"}
- POST $B/auth/login {"email":"<OWNER_EMAIL>","password":"<OWNER_PASSWORD>"} -> <PLATFORM_TOKEN>
- POST $B/app-auth/<APP_ID>/login {"email":"<CUSTOMER_EMAIL>","password":"<CUSTOMER_PASSWORD>"} -> <APP_TOKEN>
- GET $B/store/home with <APP_TOKEN> -> 200
- E2E-8: customer A's login on <APP_B_ID> -> 401 INVALID_CREDENTIALS
- E2E-8: A's token on GET $B/store/home?appId=<APP_B_ID> -> only A's data
- A's token on GET $B/store-admin/<APP_B_ID>/products -> 403 WRONG_TOKEN_TYPE; on GET $B/apps/<USER_ID> -> 403
- Store admin with <PLATFORM_TOKEN> on an owned app: POST $B/store-admin/<APP_ID>/categories {"name":"smoke"} -> 201; GET .../products?page=0&size=20 -> 200 {items,page,size,total}; DELETE the category -> 204
- POST $B/app-auth/tpl-store/preview {} -> 200 token; GET $B/store/categories/scat-shoes/products with it -> 200, demo rows (tpl-store)

## Rehearsal on a restored copy of the live DB (BE-9, before R1; dump stays local, never in the repo)
Live DB: Neon Postgres 18.7 (sslmode=require), measured with select version(). Local binaries: zonky 18.7.0 (postgres/initdb only, no pg_dump); the box pg_dump is 14 and cannot dump a v18 server.
1. Dump: pg_dump from a v18 client (Owner laptop) -> file in /tmp, mode 600. Fallback without pg_dump 18: create the schema locally by running the OLD jar a92994e on an empty local PG 18 (ddl-auto=update), then copy data table by table with psql \copy (read-only on live).
2. Local PG 18.7 on a free port; restore; compare row counts (users, user_apps, store_*, coupons, orders) against live.
3. Run the branch jar on it (DB_URL/DB_USER/DB_PASSWORD env, strong JWT_SECRET); wait for health; repeat the whole smoke; read the boot log for schema errors.
4. Run the old jar a92994e on the same migrated copy (rollback proof): health, login, store/home.
5. Delete the dump, the local DB and the data dir. Record: live PG version (18.7), export taken yes/no, restore tried yes/no.

## Check after boot
- Sequences (read-only, no values printed beyond counts): for every table with an identity id (coupon_uses, cart_entries, favorite_items, order_ratings, orders, saved_addresses, booking_chat_messages, support_messages) check `select last_value from pg_sequences` is >= `max(id)` of its table. If any sequence is behind, STOP and report: the next insert would fail with a duplicate key. Never fix it by a live write without the Owner's explicit go.
- Log: no schema errors; tables coupons_v2 and coupon_uses_v2 exist; old coupons and coupon_uses rows still there (orphans).
- Row tpl-store in user_apps; the 6 store tables have app_id default 'tpl-store'. Existing users still log in.

## DB password change in the R1 window (Owner decision, with the deploy)
The agent handled the live DB password in scripts while working (read from the backend env backup, never printed, not in the repo). So the password is rotated in the R1 window: (1) new password in the Neon console (Owner); (2) back up the live env, then env PUT with the new DB_PASSWORD and ALL other vars unchanged (PUT replaces everything), in the same window as the deploy so there is one restart; (3) warm-up, health, one login; (4) delete the old env backups from the sandbox (they hold the old values). No value in chat, repo or logs.

## Rollback (boot fails or smoke fails; needs the kept slot)
Rollback = ONE deploy of a92994e (git revert on main, push), and it needs no DB change: the old jar was run locally on the migrated Postgres schema and booted, logged in and served store routes. A config-only fault is fixed by env PUT after backup (no slot). After rollback: warm-up, health, one login. Stop and report.

## Warnings
- Postgres: rehearsed on a local Postgres 18.7 (zonky binaries, same as live 18.7) restored from a read-only copy of the live data: 50 tables, 283 rows live = 283 local. Phase A (old jar before), B (branch jar migration), C (old jar after): the same 88 routes gave identical status codes in A and C, 0 ERROR lines in A, B and C.
- Rehearsal trap: a table copy with psql \copy does NOT advance identity sequences. Without setval the old jar fails with a duplicate key on coupon_uses_pkey (500 on store-coupons). That was a rehearsal artifact: live coupon_uses_id_seq is 3. A real dump/restore carries the sequences.
- signing_url: the backend adds the input signing_url to the dispatch ONLY when signing is enabled (not null). If it is enabled and build-apk.yml does not define that input, GitHub rejects the dispatch (unexpected input). Signing stays OFF for R1: leave it unset.
- Dispatch uses ref=main: E2E-3 is valid only AFTER the library branch is merged into main (frontend repo).
- Free tier sleeps; containers went STOPPED twice on 2026-11-28 (alwaysOn=false).

## Web publish (production host: https://www.benaa.site)
0. The pages.dev host `app-builder-demo.pages.dev` redirects to the custom domain through the bootstrap guard in `app/web/index.html` (Pages cannot do a domain-level redirect in `_redirects`); share only `https://www.benaa.site`.
1. At the wanted commit run `tools/build_web.sh <backend host>` (host only, no /api/v1); it writes build/web/version.txt = the short sha and injects `window.__BUILD` into build/web/index.html.
2. Zip the `web/` folder (root name `web`) and hand it to the backend agent.
3. The backend agent publishes to Cloudflare Pages and checks: version.txt = the sha and the md5 of main.dart.js = the one in the zip. A push to main does not publish the web by itself.
