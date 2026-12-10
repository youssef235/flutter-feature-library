/**
 * One place where a generated site learns which app it belongs to and where
 * that app's API lives. Everything else reads this.
 */

import { appConfigPath, siteManifest } from './manifest';

/** The API root the manifest names, always ending at `/api/v1`. */
function v1Root(baseUrl: string): string {
  const base = baseUrl.replace(/\/+$/, '');
  return /\/api\/v1$/.test(base) ? base : `${base}/api/v1`;
}

export const siteConfig = {
  /** The generated app this site is the website for. */
  appId: process.env.BANNA_APP_ID ?? siteManifest.appId ?? 'tpl-store',
  /**
   * The palette choice for a site whose manifest carries no colours (the
   * experiment site). A generated site's colours come from its manifest.
   */
  paletteId: process.env.BANNA_PALETTE_ID ?? 'mono',
  /** The platform API the app itself talks to. */
  apiBaseUrl: process.env.BANNA_API_BASE_URL ?? siteManifest.api?.baseUrl ?? 'https://binaa-api-proxy.ynader2017.workers.dev',
  /** Where the browser sends API calls: the same-origin proxy (public/_worker.js). */
  browserApiPath: '/api',
  /** The app's own config, which carries the live theme. */
  appConfigPath: appConfigPath(),
} as const;

export const serverApiBase = v1Root(siteConfig.apiBaseUrl);
