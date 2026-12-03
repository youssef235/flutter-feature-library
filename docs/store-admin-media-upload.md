# Store admin media upload (DRAFT, not implemented, not pushed to the backend)

Status: frontend half is done (`StoreAdminRepository.uploadImage`, `POST store-admin/{appId}/media`).
The backend half is a proposal only. Per the rules it is not pushed before the Owner's approval
and the Architect's authorization. No storage key is used or created by this document.

## Endpoint

`POST /api/v1/store-admin/{appId}/media` (multipart/form-data, field `file`)

- Auth: same as the rest of `/store-admin/**` (app owner token or MANAGER token for that appId).
- Accepted types: image/jpeg, image/png, image/webp. Check magic bytes, not only the header.
- Max size: 5 MB (the client resizes to width 1600, quality 85 before sending).
- Reply 201: `{ "imageUrl": "https://..." }` (an https URL the apps can load with `Image.network`).
- Errors: `{message, code}`. Codes: `INVALID_IMAGE` (type or empty), `TOO_LARGE` (413),
  `QUOTA_EXCEEDED` (per-app cap, suggestion 200 files or 300 MB), `UNAUTHORIZED`, `FORBIDDEN`.
- Object key: `apps/{appId}/{uuid}.{ext}` (never the client filename). Cache header
  `public, max-age=31536000, immutable` (keys are unique).
- Deleting a product or category does not delete its object in v1 (listed as a known gap);
  deleting an app should delete the `apps/{appId}/` prefix.

## Storage choice (Owner decision relayed 1:03 AM: R2 or free storage, Supabase Storage for now)

Checked from the vendors' own pages today:

| | Cloudflare R2 | Supabase Storage (Free) |
|---|---|---|
| Free quota | 10 GB-month storage, 1M Class A and 10M Class B ops per month, free egress | 1 GB file storage, 5 GB egress, 50 MB max file |
| Card needed | The docs say you complete a checkout flow to add an R2 subscription. NOT verified whether a card is required. Treat as likely yes until the Owner checks. | No card stated on the free plan |
| Catch | Billed beyond the free quota | Free projects are paused after 1 week of inactivity (images stop loading); 2 active projects max |

Sources: https://developers.cloudflare.com/r2/pricing/ , https://developers.cloudflare.com/r2/get-started/ ,
https://supabase.com/pricing , https://supabase.com/docs/guides/storage/uploads/file-limits

Recommendation: the backend talks to storage behind one interface (`MediaStore.put(key, bytes, type) -> url`),
so the provider can change without touching the app. Start on Supabase Storage free if the Owner will not add a card,
but be clear it pauses after a week without use, so it is for testing only. For real customers use R2 (needs the
Owner's own account and key, given through the secure vault, never in chat or the repo).

## Tests the backend needs before it can be called done

wrong type, empty file, over 5 MB, no token, token of another app, manager token of this app, valid upload returns a
loadable URL, quota exceeded, key does not contain the client filename.
