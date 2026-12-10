'use client';

import { useEffect, useState } from 'react';
import { browserMenu } from '@/lib/catalog';
import type { RestaurantMenu } from '../domain/menu';

/**
 * The menu the page shows: what the build baked, replaced by the API's answer
 * as soon as it arrives, so a dish added after the last build still appears.
 */
export function useMenu(built: RestaurantMenu): RestaurantMenu {
  const [menu, setMenu] = useState(built);

  useEffect(() => {
    let active = true;
    browserMenu()
      .menu()
      .then((fresh) => {
        if (active && fresh.items.length > 0) setMenu(fresh);
      })
      .catch(() => {
        /* the baked menu stands */
      });
    return () => {
      active = false;
    };
  }, []);

  return menu;
}
