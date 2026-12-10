import type { Transport } from '@/lib/http';
import type { Profile, ProfileRepository, ProfileUpdate } from '../domain/profile';

export function createProfileRepository(transport: Transport): ProfileRepository {
  return {
    get: (userId) => transport<Profile>(`/profiles/${encodeURIComponent(userId)}`),
    update: (userId, changes: ProfileUpdate) =>
      transport<Profile>(`/profiles/${encodeURIComponent(userId)}`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(changes),
      }),
  };
}
