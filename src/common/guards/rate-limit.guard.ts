import { Injectable, CanActivate, ExecutionContext, HttpException, HttpStatus } from '@nestjs/common';
import { RateLimiterRedis } from 'rate-limiter-flexible';
import { ConfigService } from '../../config/config.service';
import Redis from 'ioredis';

/**
 * Rate Limit Guard
 * Redis-based rate limiting using rate-limiter-flexible
 * Prevents abuse by limiting requests per IP/user
 */
@Injectable()
export class RateLimitGuard implements CanActivate {
  private rateLimiter: RateLimiterRedis;

  constructor(private readonly configService: ConfigService) {
    const redis = new Redis({
      host: configService.redis.host,
      port: configService.redis.port,
      password: configService.redis.password || undefined,
      db: configService.redis.db,
    });

    this.rateLimiter = new RateLimiterRedis({
      storeClient: redis,
      keyPrefix: 'rl',
      points: configService.rateLimit.points,
      duration: configService.rateLimit.duration,
      blockDuration: configService.rateLimit.blockDuration, 
    });
  }

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest();
    const key = `${request.ip}:${request.body?.email || 'anonymous'}`;
    
    try {
      await this.rateLimiter.consume(key);
      return true;
    } catch (rejRes: unknown) {
      const msBeforeNext = (rejRes as { msBeforeNext?: number })?.msBeforeNext ?? 0;
      const remainingTime = Math.round(msBeforeNext / 1000) || 1;
      throw new HttpException(
        {
          statusCode: HttpStatus.TOO_MANY_REQUESTS,
          message: 'Too many requests, please try again later',
          retryAfter: remainingTime,
        },
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }
  }
}
