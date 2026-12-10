'use client';

import { useEffect, useState } from 'react';

/**
 * Keeps a page on the owner's current data.
 *
 * The page is built from the catalogue at build time, so it paints with real
 * content and no spinner. This then asks the same API the app asks, through
 * the site's same-origin proxy, and swaps in anything that changed. A failed
 * call, or an answer that does not identify itself, leaves the built content
 * in place: a stale page beats a broken one.
 */
export function useLive<T>(
  initial: T,
  key: string,
  load: () => Promise<T>,
  usable: (fresh: T) => boolean = () => true,
): T {
  const [value, setValue] = useState(initial);

  useEffect(() => {
    let active = true;
    load()
      .then((fresh) => {
        if (active && usable(fresh)) setValue(fresh);
      })
      .catch(() => {
        /* keep the built content */
      });
    return () => {
      active = false;
    };
    // `load` and `usable` are re-created per render by design; `key` is the
    // thing that identifies the request.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [key]);

  return value;
}
