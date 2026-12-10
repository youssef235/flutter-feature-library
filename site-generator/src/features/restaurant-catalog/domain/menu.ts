/**
 * The restaurant menu as the site speaks about it: plain data and a port.
 * The wire shape is the app's own (`GET /catalog/menu`), mirrored field for
 * field, so the site and the app can never disagree about a dish.
 */

export type MenuOption = { id: string; label: string; price: number };

export type MenuItem = {
  id: string;
  categoryId: string;
  name: string;
  description: string;
  price: number;
  badge: string;
  rating: number | null;
  ratingCount: number | null;
  calories: number | null;
  sizes: MenuOption[];
  extras: MenuOption[];
  imageUrl: string | null;
};

export type MenuCategory = { id: string; name: string };

export type Restaurant = {
  id: string;
  name: string;
  cuisines: string;
  rating: number;
  ratingCount: number;
  deliveryTime: string;
  deliveryFee: number;
};

export type RestaurantMenu = {
  restaurant: Restaurant;
  categories: MenuCategory[];
  items: MenuItem[];
};

export const emptyRestaurant: Restaurant = {
  id: '',
  name: '',
  cuisines: '',
  rating: 0,
  ratingCount: 0,
  deliveryTime: '',
  deliveryFee: 0,
};

export const emptyMenu: RestaurantMenu = { restaurant: emptyRestaurant, categories: [], items: [] };

export function itemsIn(menu: RestaurantMenu, categoryId: string): MenuItem[] {
  return menu.items.filter((item) => item.categoryId === categoryId);
}

export function findMenuItem(menu: RestaurantMenu, id: string): MenuItem | null {
  return menu.items.find((item) => item.id === id) ?? null;
}

export type MenuRepository = { menu(): Promise<RestaurantMenu> };
