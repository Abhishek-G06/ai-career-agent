import {
  Controller,
  Post,
  Headers,
  RawBodyRequest,
  Req,
  HttpCode,
  HttpStatus,
  Logger,
  BadRequestException, 
  InternalServerErrorException,
} from '@nestjs/common';
import { Public } from '../../common/decorators/public.decorator';
import { ConfigService } from '../../config/config.service';
import Stripe from 'stripe';

/**
 * Stripe Webhook Controller
 * Handles Stripe webhook events with signature verification
 * Verifies webhook signatures to prevent unauthorized requests
 */
@Controller('billing/webhooks/stripe')
export class StripeWebhookController {
  private readonly logger = new Logger(StripeWebhookController.name);
  private readonly stripe: Stripe;

  constructor(private readonly configService: ConfigService) {
    const secretKey = this.configService.stripe.secretKey;
    if (!secretKey) throw new Error('STRIPE_SECRET_KEY is not configured');
    this.stripe = new Stripe(secretKey, {
      apiVersion: '2023-10-16',
    });
  }

  @Post()
  @Public()
  @HttpCode(HttpStatus.OK)
  async handleWebhook(
    @Req() req: RawBodyRequest<Request>,
    @Headers('stripe-signature') signature: string,
  ): Promise<{ received: boolean }> {
    if (!signature) {
      this.logger.warn('Missing Stripe signature header');
      throw new BadRequestException('Missing Stripe signature');
    }

    const webhookSecret = this.configService.stripe.webhookSecret;
    if (!webhookSecret) {
      throw new InternalServerErrorException('Stripe webhook secret not configured');
    }

    let event: Stripe.Event;

    try {
      // Verify webhook signature
      event = this.stripe.webhooks.constructEvent(
        req.rawBody as Buffer,
        signature,
        webhookSecret,
      );
    } catch (err) {
      this.logger.error(`Webhook signature verification failed: ${err instanceof Error ? err.message : 'Unknown error'}`);
      throw new BadRequestException('Invalid webhook signature');
    }

    // Handle different event types
    switch (event.type) {
      case 'customer.subscription.created':
      case 'customer.subscription.updated':
        await this.handleSubscriptionChange(event.data.object as Stripe.Subscription);
        break;

      case 'customer.subscription.deleted':
        await this.handleSubscriptionDeleted(event.data.object as Stripe.Subscription);
        break;

      case 'invoice.payment_succeeded':
        await this.handlePaymentSucceeded(event.data.object as Stripe.Invoice);
        break;

      case 'invoice.payment_failed':
        await this.handlePaymentFailed(event.data.object as Stripe.Invoice);
        break;

      default:
        this.logger.log(`Unhandled event type: ${event.type}`);
    }

    return { received: true };
  }

  private async handleSubscriptionChange(subscription: Stripe.Subscription): Promise<void> {
    this.logger.log(`Subscription ${subscription.id} changed`);
    // TODO: Update user tier based on subscription
  }

  private async handleSubscriptionDeleted(subscription: Stripe.Subscription): Promise<void> {
    this.logger.log(`Subscription ${subscription.id} deleted`);
    // TODO: Downgrade user to free tier
  }

  private async handlePaymentSucceeded(invoice: Stripe.Invoice): Promise<void> {
    this.logger.log(`Payment succeeded for invoice ${invoice.id}`);
    // TODO: Update billing records
  }

  private async handlePaymentFailed(invoice: Stripe.Invoice): Promise<void> {
    this.logger.warn(`Payment failed for invoice ${invoice.id}`);
    // TODO: Handle payment failure (notify user, update subscription status)
  }
}
