import { Module } from '@nestjs/common';
import { ConfigModule } from '../config/config.module';
import { AIProviderService } from './services/ai-provider.service';
import { CircuitBreakerService } from './services/circuit-breaker.service';

@Module({
  imports: [ConfigModule],
  providers: [AIProviderService, CircuitBreakerService],
  exports: [AIProviderService, CircuitBreakerService],
})
export class AIModule {}
