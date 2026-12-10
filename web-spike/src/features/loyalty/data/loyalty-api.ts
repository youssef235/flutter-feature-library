/** Loyalty's data layer: the app's own `GET /loyalty/{userId}`. */

import type { Transport } from '@/lib/http';
import { emptyLoyalty, type Loyalty, type LoyaltyRepository, type PointsEntry, type Reward } from '../domain/loyalty';

const text = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');
const num = (value: unknown, fallback = 0): number =>
  typeof value === 'number' && Number.isFinite(value) ? value : fallback;
const list = (value: unknown): Record<string, unknown>[] =>
  Array.isArray(value) ? value.map((entry) => (entry ?? {}) as Record<string, unknown>) : [];

export function parseLoyalty(raw: unknown): Loyalty {
  const source = (raw ?? {}) as Record<string, unknown>;
  const rewards: Reward[] = list(source.rewards).map((entry) => ({
    id: text(entry.id),
    title: text(entry.title),
    subtitle: text(entry.subtitle),
    cost: num(entry.cost),
    locked: entry.locked === true,
    unlockLabel: text(entry.unlockLabel),
  }));
  const history: PointsEntry[] = list(source.history).map((entry) => ({
    label: text(entry.label),
    pointsDelta: num(entry.pointsDelta),
    at: text(entry.at),
  }));
  return {
    ...emptyLoyalty,
    points: num(source.points),
    lifetimePoints: num(source.lifetimePoints),
    tierLabel: text(source.tierLabel),
    nextTierLabel: text(source.nextTierLabel),
    nextTierPerks: text(source.nextTierPerks),
    rewards,
    history,
  };
}

export function createLoyaltyRepository(transport: Transport): LoyaltyRepository {
  return { overview: async () => parseLoyalty(await transport<unknown>('/loyalty/me')) };
}
