import { Module } from '@nestjs/common';
import { ConfigModule } from '../config/config.module';
import { StripeWebhookController } from './controllers/stripe-webhook.controller';

@Module({
  imports: [ConfigModule],
  controllers: [StripeWebhookController],
})
export class BillingModule {}
