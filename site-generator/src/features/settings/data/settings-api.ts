import type { Transport } from '@/lib/http';
import type { Settings, SettingsRepository } from '../domain/settings';

export function createSettingsRepository(transport: Transport): SettingsRepository {
  return {
    get: (userId) => transport<Settings>(`/settings/${encodeURIComponent(userId)}`),
    update: (userId, settings) =>
      transport<Settings>(`/settings/${encodeURIComponent(userId)}`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(settings),
      }),
  };
}
