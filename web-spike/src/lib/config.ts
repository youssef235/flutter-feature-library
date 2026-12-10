/**
 * One place where a generated site learns which app it belongs to and where
 * that app's API lives. Everything else reads this.
 */

export const siteConfig = {
  /** The generated app this site is the website for. */
  appId: process.env.BANNA_APP_ID ?? 'tpl-store',
  /** The platform API the app itself talks to. */
  apiBaseUrl: process.env.BANNA_API_BASE_URL ?? 'https://binaa-api-proxy.ynader2017.workers.dev',
  /** Where the browser sends API calls: the same-origin proxy (public/_worker.js). */
  browserApiPath: '/api',
} as const;

export const serverApiBase = `${siteConfig.apiBaseUrl.replace(/\/+$/, '')}/api/v1`;
