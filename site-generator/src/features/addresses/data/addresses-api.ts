import type { Transport } from '@/lib/http';
import type { AddressesRepository, NewAddress } from '../domain/address';

type Envelope = { addresses?: unknown };

export function createAddressesRepository(transport: Transport): AddressesRepository {
  const list = async (userId: string) => {
    const answer = await transport<Envelope | unknown[]>(`/addresses/${encodeURIComponent(userId)}`);
    const rows = Array.isArray(answer) ? answer : ((answer as Envelope).addresses ?? []);
    return rows as Awaited<ReturnType<AddressesRepository['list']>>;
  };
  return {
    list,
    add: (userId, address: NewAddress) =>
      transport(`/addresses/${encodeURIComponent(userId)}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(address),
      }),
    update: (userId, addressId, address: NewAddress) =>
      transport(`/addresses/${encodeURIComponent(userId)}/${addressId}`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(address),
      }),
    remove: async (userId, addressId) => {
      await transport(`/addresses/${encodeURIComponent(userId)}/${addressId}`, { method: 'DELETE' });
    },
  };
}
