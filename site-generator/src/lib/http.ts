/**
 * A transport is "call this API path and give me the parsed JSON". The server
 * and the browser build one each: same paths, same parsing, one code path for
 * every feature.
 */

export type Transport = <T>(path: string, init?: RequestInit) => Promise<T>;

export type TransportOptions = {
  /** Headers every call carries, resolved per request (e.g. a bearer token). */
  headers?: () => Record<string, string>;
  /** `no-store` for live data in the browser; omit for build-time snapshots. */
  cache?: RequestCache;
};

export class HttpError extends Error {
  constructor(
    readonly status: number,
    message: string,
  ) {
    super(message);
    this.name = 'HttpError';
  }
}

export function createFetchTransport(baseUrl: string, options: TransportOptions = {}): Transport {
  const base = baseUrl.replace(/\/+$/, '');
  return async <T,>(path: string, init?: RequestInit): Promise<T> => {
    const url = `${base}${path.startsWith('/') ? path : `/${path}`}`;
    const response = await fetch(url, {
      ...init,
      ...(options.cache ? { cache: options.cache } : {}),
      headers: { Accept: 'application/json', ...(options.headers?.() ?? {}), ...(init?.headers ?? {}) },
    });
    if (!response.ok) {
      throw new HttpError(response.status, `GET ${path} failed with ${response.status}`);
    }
    return (await response.json()) as T;
  };
}
