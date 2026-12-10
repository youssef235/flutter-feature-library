/**
 * Server-side app session.
 *
 * A generated app signs its visitors in through `/api/v1/app-auth/{appId}` and
 * sends the returned token as `Authorization: Bearer …` on every store call.
 * A public page has to read the catalogue before anyone signs in, so the
 * server does what the platform's own preview does: it opens one preview
 * session for the app and reuses it until it expires. That call creates no new
 * user row, and the token never reaches the browser.
 */

import { serverApiBase, siteConfig } from './config';
import { createFetchTransport, type Transport } from './http';

type AppAuthResponse = { token: string; appId: string; userId: string };

let cached: { token: string; expiresAt: number } | null = null;

function jwtExpiry(token: string): number {
  const payload = token.split('.')[1];
  if (!payload) return Date.now() + 60_000;
  try {
    const json = JSON.parse(Buffer.from(payload, 'base64url').toString('utf8')) as { exp?: number };
    return typeof json.exp === 'number' ? json.exp * 1000 : Date.now() + 60_000;
  } catch {
    return Date.now() + 60_000;
  }
}

export async function appToken(): Promise<string> {
  const now = Date.now();
  if (cached && cached.expiresAt - 60_000 > now) return cached.token;

  const transport = createFetchTransport(serverApiBase);
  const session = await transport<AppAuthResponse>(`/app-auth/${siteConfig.appId}/preview`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: '{}',
  });

  cached = { token: session.token, expiresAt: jwtExpiry(session.token) };
  return session.token;
}

/** The transport every feature uses on the server: the app's token attached. */
export function serverTransport(): Transport {
  const transport = createFetchTransport(serverApiBase);
  return async <T,>(path: string, init?: RequestInit): Promise<T> =>
    transport<T>(path, {
      ...init,
      headers: { Authorization: `Bearer ${await appToken()}`, ...(init?.headers ?? {}) },
    });
}
