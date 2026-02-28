import { Module, Global } from '@nestjs/common';
import { APP_GUARD, APP_FILTER, APP_INTERCEPTOR } from '@nestjs/core';
import { JwtAuthGuard } from './guards/jwt-auth.guard';
import { TierGuard } from './guards/tier.guard';
import { RateLimitGuard } from './guards/rate-limit.guard';
import { HttpExceptionFilter } from './filters/http-exception.filter';
import { LoggingInterceptor } from './interceptors/logging.interceptor';
import { CostTrackingInterceptor } from './interceptors/cost-tracking.interceptor';
import { SafeUrlFetcher } from './utils/safe-url-fetcher.util';
import { ConfigModule } from '../config/config.module';
import { HealthController } from './controllers/health.controller';

@Global()
@Module({
  imports: [ConfigModule],
  controllers: [HealthController],
  providers: [
    SafeUrlFetcher,
    {
      provide: APP_GUARD,
      useClass: JwtAuthGuard,
    },
    {
      provide: APP_GUARD,
      useClass: TierGuard,
    },
    {
      provide: APP_GUARD,
      useClass: RateLimitGuard,
    },
    {
      provide: APP_FILTER,
      useClass: HttpExceptionFilter,
    },
    {
      provide: APP_INTERCEPTOR,
      useClass: LoggingInterceptor,
    },
    {
      provide: APP_INTERCEPTOR,
      useClass: CostTrackingInterceptor,
    },
  ],
  exports: [SafeUrlFetcher],
})
export class CommonModule {}
