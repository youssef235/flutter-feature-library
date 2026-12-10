/** A person's points, tier and rewards as the site speaks about them.
 *  The wire shape is the app's own (`GET /loyalty/{userId}`). */

export type Reward = { id: string; title: string; subtitle: string; cost: number; locked: boolean; unlockLabel: string };

export type PointsEntry = { label: string; pointsDelta: number; at: string };

export type Loyalty = {
  points: number;
  lifetimePoints: number;
  tierLabel: string;
  nextTierLabel: string;
  nextTierPerks: string;
  rewards: Reward[];
  history: PointsEntry[];
};

export const emptyLoyalty: Loyalty = {
  points: 0,
  lifetimePoints: 0,
  tierLabel: '',
  nextTierLabel: '',
  nextTierPerks: '',
  rewards: [],
  history: [],
};

export type LoyaltyRepository = { overview(): Promise<Loyalty> };
