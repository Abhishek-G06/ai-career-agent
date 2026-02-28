import { SetMetadata } from '@nestjs/common';

export const TIER_KEY = 'tier';
export type Tier = 'free' | 'pro' | 'enterprise';

export const RequireTier = (tier: Tier) => SetMetadata(TIER_KEY, tier);
