/** Something the person saved, as the site speaks about it. The wire shape is
 *  the app's own (`GET /favorites/{userId}` and `GET /store-favorites/{userId}`). */

export type Favorite = { itemId: string; itemName: string; price: number; rating: number };

export const noFavorites: Favorite[] = [];

export type FavoritesRepository = { list(): Promise<Favorite[]> };
