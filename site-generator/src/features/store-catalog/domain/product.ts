/**
 * The store catalogue as the rest of the system speaks about it: plain
 * data, no transport, no framework. Any layer may import this file.
 */

export type Product = {
  id: string;
  categoryId: string;
  name: string;
  brand: string;
  description: string;
  price: number;
  oldPrice: number | null;
  discountPercent: number | null;
  rating: number;
  ratingCount: number;
  soldCount: number;
  isNew: boolean;
  sizes: string[];
  colors: string[];
  imageUrl: string | null;
};

export type Category = {
  id: string;
  name: string;
  subtitle: string;
  productCount: number;
  imageUrl: string | null;
};

export type StoreHome = {
  storeName: string;
  categories: Category[];
  /** The three rails the app's home answers with. A product may sit in more
   *  than one of them, or in none. */
  flashProducts: Product[];
  newProducts: Product[];
  featuredProducts: Product[];
};

