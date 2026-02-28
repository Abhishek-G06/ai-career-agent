import { Injectable, CanActivate, ExecutionContext, ForbiddenException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { TIER_KEY, Tier } from '../decorators/tier.decorator';

/**
 * Tier Guard
 * Enforces subscription tier requirements for routes
 * Compares user's tier with required tier (free < pro < enterprise)
 */
@Injectable()
export class TierGuard implements CanActivate {
  private readonly tierHierarchy: Record<Tier, number> = {
    free: 1,
    pro: 2,
    enterprise: 3,
  };

  constructor(private reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    const requiredTier = this.reflector.getAllAndOverride<Tier>(TIER_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);

    if (!requiredTier) {
      return true;
    }

    const request = context.switchToHttp().getRequest();
    const user = request.user;

    if (!user || !user.tier) {
      throw new ForbiddenException('User tier information not found');
    }

    const userTierLevel = this.tierHierarchy[user.tier as Tier] || 0;
    const requiredTierLevel = this.tierHierarchy[requiredTier];

    if (userTierLevel < requiredTierLevel) {
      throw new ForbiddenException(
        `This feature requires ${requiredTier} tier. Your current tier is ${user.tier}.`,
      );
    }

    return true;
  }
}
