/** A saved address, as the app's own addresses endpoint carries it. */

export type SavedAddress = {
  id: number;
  label: string;
  details: string;
  phone: string | null;
  note: string | null;
  isDefault: boolean;
};

export type NewAddress = {
  label: string;
  details: string;
  phone?: string;
  note?: string;
  makeDefault?: boolean;
};

export type AddressesRepository = {
  list(userId: string): Promise<SavedAddress[]>;
  add(userId: string, address: NewAddress): Promise<SavedAddress>;
  update(userId: string, addressId: number, address: NewAddress): Promise<SavedAddress>;
  remove(userId: string, addressId: number): Promise<void>;
};
