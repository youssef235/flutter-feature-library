'use client';

import { useEffect, useState } from 'react';
import { basePath } from './paths';

/**
 * The last segment of the address, for a runtime page: the worker sends every
 * `/venues/<id>/` this build has no page for here, and the page asks the API
 * for that id. No rebuild, no redeploy.
 */
export function useAddressId(): string | null {
  const [id, setId] = useState<string | null>(null);

  useEffect(() => {
    const path = window.location.pathname.replace(basePath, '').replace(/\/+$/, '');
    const last = path.split('/').filter(Boolean).pop() ?? '';
    setId(last === 'view' || last === 'slots' ? '' : decodeURIComponent(last));
  }, []);

  return id;
}
