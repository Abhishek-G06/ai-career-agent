import { Controller, Get } from '@nestjs/common';
import { Public } from '../decorators/public.decorator';

/**
 * Health Check Controller
 * Provides health check endpoint for monitoring
 */
@Controller('health')
export class HealthController {
  @Get()
  @Public()
  check(): { status: string; timestamp: string } {
    return {
      status: 'ok',
      timestamp: new Date().toISOString(),
    };
  }
}
