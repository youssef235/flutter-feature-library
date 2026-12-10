/**
 * Build-time menu, for the pages a static export can prerender.
 *
 * One read, cached for the build, exactly like the store catalogue: if the API
 * does not answer the build still succeeds and every page fills itself from the
 * API in the browser.
 */

import snapshot from '@/data/menu-snapshot.json';
import { emptyMenu, type RestaurantMenu } from '@/features/restaurant-catalog/domain/menu';
import { createMenuRepository } from '@/features/restaurant-catalog/data/menu-api';
import { serverTransport } from './app-auth';

let cached: Promise<RestaurantMenu> | null = null;

async function load(): Promise<RestaurantMenu> {
  if (process.env.BANNA_CATALOG === 'none') return emptyMenu;
  if (process.env.BANNA_CATALOG === 'fixture') {
    console.info('[menu] building from the committed menu fixture (development build)');
    return snapshot as unknown as RestaurantMenu;
  }
  try {
    return await createMenuRepository(serverTransport()).menu();
  } catch (error) {
    console.warn(`[menu] API did not answer (${(error as Error).message}); pages fill in the browser`);
    return emptyMenu;
  }
}

export function loadMenu(): Promise<RestaurantMenu> {
  if (!cached) cached = load();
  return cached;
}
