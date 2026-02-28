import { Injectable, Logger } from '@nestjs/common';
import Redis from 'ioredis';
import { ConfigService } from '../../config/config.service';

export interface CircuitBreakerState {
  isOpen: boolean;
  failures: number;
  lastFailureTime: number | null;
  successCount: number;
}

/**
 * Circuit Breaker Service
 * Redis-based circuit breaker to prevent cascading failures
 * Opens circuit after threshold failures, closes after success threshold
 */
@Injectable()
export class CircuitBreakerService {
  private readonly logger = new Logger(CircuitBreakerService.name);
  private readonly redis: Redis;
  private readonly failureThreshold = 5;
  private readonly successThreshold = 2;
  private readonly timeout = 60000; // 60 seconds

  constructor(private readonly configService: ConfigService) {
    this.redis = new Redis({
      host: configService.redis.host,
      port: configService.redis.port,
      password: configService.redis.password || undefined,
      db: configService.redis.db,
    });
  }

  /**
   * Records a failure for a service
   */
  async recordFailure(serviceName: string): Promise<void> {
    const key = `circuit:${serviceName}`;
    const state = await this.getState(serviceName);

    state.failures += 1;
    state.lastFailureTime = Date.now();

    if (state.failures >= this.failureThreshold) {
      state.isOpen = true;
      this.logger.warn(`Circuit breaker opened for ${serviceName}`);
    }

    await this.setState(serviceName, state);
  }

  /**
   * Records a success for a service
   */
  async recordSuccess(serviceName: string): Promise<void> {
    const state = await this.getState(serviceName);

    if (state.isOpen) {
      state.successCount += 1;

      if (state.successCount >= this.successThreshold) {
        state.isOpen = false;
        state.failures = 0;
        state.successCount = 0;
        this.logger.log(`Circuit breaker closed for ${serviceName}`);
      }
    } else {
      state.failures = Math.max(0, state.failures - 1);
    }

    await this.setState(serviceName, state);
  }

  /**
   * Checks if circuit is open (service unavailable)
   */
  async isOpen(serviceName: string): Promise<boolean> {
    const state = await this.getState(serviceName);

    if (!state.isOpen) {
      return false;
    }

    // Check if timeout has passed
    if (state.lastFailureTime && Date.now() - state.lastFailureTime > this.timeout) {
      // Half-open state - allow one request to test
      return false;
    }

    return true;
  }

  /**
   * Gets current circuit breaker state
   */
  private async getState(serviceName: string): Promise<CircuitBreakerState> {
    const key = `circuit:${serviceName}`;
    const data = await this.redis.get(key);

    if (!data) {
      return {
        isOpen: false,
        failures: 0,
        lastFailureTime: null,
        successCount: 0,
      };
    }

    return JSON.parse(data) as CircuitBreakerState;
  }

  /**
   * Sets circuit breaker state
   */
  private async setState(serviceName: string, state: CircuitBreakerState): Promise<void> {
    const key = `circuit:${serviceName}`;
    await this.redis.setex(key, 3600, JSON.stringify(state)); // Expire after 1 hour
  }
}
