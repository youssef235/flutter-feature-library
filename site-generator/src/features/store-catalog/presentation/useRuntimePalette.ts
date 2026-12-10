'use client';

import { useEffect, useState } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { withSiteTheme } from '@/design/bold/tokens';
import { siteConfig } from '@/lib/config';
import { createFetchTransport } from '@/lib/http';
import { manifestBasePalette } from '@/lib/site-palette';

/**
 * The site's colours, kept current without a rebuild.
 *
 * The palette and the component set are fixed at build time; the theme is not.
 * The app's own config carries the live theme, so one read of it on the first
 * page a visitor opens is enough to show a colour the owner changed a minute
 * ago. The built palette paints until the answer arrives, and a failed read
 * leaves the built colours in place.
 */

type AppConfigTheme = {
  primaryColor?: string;
  secondaryColor?: string;
  cardColor?: string;
  backgroundColor?: string;
} | null;

let pending: Promise<BoldPalette> | null = null;

async function fetchPalette(): Promise<BoldPalette> {
  const transport = createFetchTransport(siteConfig.browserApiPath, { cache: 'no-store' });
  const config = await transport<{ theme?: AppConfigTheme }>(siteConfig.appConfigPath);
  return withSiteTheme(manifestBasePalette(siteConfig.paletteId), config.theme ?? null);
}

function load(): Promise<BoldPalette> {
  pending ??= fetchPalette();
  return pending;
}

export function useRuntimePalette(built: BoldPalette): BoldPalette {
  const [palette, setPalette] = useState(built);

  useEffect(() => {
    let active = true;
    load()
      .then((fresh) => {
        if (active && fresh) setPalette(fresh);
      })
      .catch(() => {
        /* the built colours stand */
      });
    return () => {
      active = false;
    };
  }, []);

  return palette;
}
