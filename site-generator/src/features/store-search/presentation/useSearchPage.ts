'use client';

import { useCallback, useEffect, useState } from 'react';
import type { Product } from '@/features/store-catalog/domain/product';
import { browserSearch } from '@/lib/catalog';

/** A search that never answers is a failure the reader can act on. */
const TIMEOUT_MS = 8000;

export type SearchState = 'idle' | 'loading' | 'ready' | 'failed';

/**
 * The search page's state. The query lives in the address (`?q=`), so a
 * search can be linked, reloaded and kept in the browser's history; the field
 * in the header is a plain GET form to this page, so search works before any
 * JavaScript runs.
 */
export function useSearchPage() {
  const [query, setQuery] = useState('');
  const [products, setProducts] = useState<Product[]>([]);
  const [state, setState] = useState<SearchState>('idle');
  const [attempt, setAttempt] = useState(0);

  useEffect(() => {
    const read = () => setQuery(new URLSearchParams(window.location.search).get('q') ?? '');
    read();
    window.addEventListener('popstate', read);
    return () => window.removeEventListener('popstate', read);
  }, []);

  useEffect(() => {
    const trimmed = query.trim();
    if (trimmed === '') {
      setProducts([]);
      setState('idle');
      return;
    }
    let active = true;
    setState('loading');
    const timer = setTimeout(() => {
      if (active) setState('failed');
    }, TIMEOUT_MS);
    browserSearch()
      .search(trimmed)
      .then((fresh) => {
        if (!active) return;
        setProducts(fresh);
        setState('ready');
      })
      .catch(() => {
        if (active) setState('failed');
      })
      .finally(() => clearTimeout(timer));
    return () => {
      active = false;
      clearTimeout(timer);
    };
  }, [query, attempt]);

  const retry = useCallback(() => setAttempt((count) => count + 1), []);

  return { query, products, state, retry };
}
