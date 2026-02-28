import { Injectable } from '@nestjs/common';
import { ConfigService as NestConfigService } from '@nestjs/config';

@Injectable()
export class ConfigService {
  constructor(private readonly configService: NestConfigService) {}

  get nodeEnv(): string {
    return this.configService.get<string>('NODE_ENV', 'development');
  }

  get port(): number {
    return this.configService.get<number>('PORT', 3000);
  }

  get apiPrefix(): string {
    return this.configService.get<string>('API_PREFIX', 'api/v1');
  }

  get database() {
    return {
      host: this.configService.get<string>('DATABASE_HOST'),
      port: this.configService.get<number>('DATABASE_PORT', 5432),
      username: this.configService.get<string>('DATABASE_USER'),
      password: this.configService.get<string>('DATABASE_PASSWORD'),
      database: this.configService.get<string>('DATABASE_NAME'),
    };
  }

  get redis() {
    return {
      host: this.configService.get<string>('REDIS_HOST'),
      port: this.configService.get<number>('REDIS_PORT', 6379),
      password: this.configService.get<string>('REDIS_PASSWORD', ''),
      db: this.configService.get<number>('REDIS_DB', 0),
    };
  }

  get jwt() {
    return {
      accessSecret: this.configService.get<string>('JWT_ACCESS_SECRET'),
      refreshSecret: this.configService.get<string>('JWT_REFRESH_SECRET'),
      accessExpiresIn: this.configService.get<string>('JWT_ACCESS_EXPIRES_IN', '15m'),
      refreshExpiresIn: this.configService.get<string>('JWT_REFRESH_EXPIRES_IN', '7d'),
    };
  }

  get stripe() {
    return {
      secretKey: this.configService.get<string>('STRIPE_SECRET_KEY'),
      webhookSecret: this.configService.get<string>('STRIPE_WEBHOOK_SECRET'),
      publishableKey: this.configService.get<string>('STRIPE_PUBLISHABLE_KEY'),
    };
  }

  get encryption() {
    return {
      key: this.configService.get<string>('ENCRYPTION_KEY'),
    };
  }

  get aiProvider() {
    return {
      apiKey: this.configService.get<string>('AI_PROVIDER_API_KEY', ''),
      baseUrl: this.configService.get<string>('AI_PROVIDER_BASE_URL', ''),
    };
  }

  get email() {
    return {
      smtpHost: this.configService.get<string>('SMTP_HOST', ''),
      smtpPort: this.configService.get<number>('SMTP_PORT', 587),
      smtpUser: this.configService.get<string>('SMTP_USER', ''),
      smtpPass: this.configService.get<string>('SMTP_PASS', ''),
      from: this.configService.get<string>('EMAIL_FROM', ''),
    };
  }

  get rateLimit() {
    return {
      points: this.configService.get<number>('RATE_LIMIT_POINTS', 5),
      duration: this.configService.get<number>('RATE_LIMIT_DURATION', 60),
      blockDuration: this.configService.get<number>('RATE_LIMIT_BLOCK_DURATION', 300),
    };
  }
}
