import { Module } from '@nestjs/common';
import { ConfigModule } from './config/config.module';
import { DatabaseModule } from './database/database.module';
import { CommonModule } from './common/common.module';
import { AuthModule } from './auth/auth.module';
import { UserModule } from './user/user.module';
import { JobModule } from './job/job.module';
import { MatchModule } from './match/match.module';
import { DraftModule } from './draft/draft.module';
import { ApplicationModule } from './application/application.module';
import { BillingModule } from './billing/billing.module';
import { EmailModule } from './email/email.module';
import { AIModule } from './ai/ai.module';
import { QueueModule } from './queue/queue.module';

@Module({
  imports: [
    ConfigModule,
    DatabaseModule,
    CommonModule,
    AuthModule,
    UserModule,
    JobModule,
    MatchModule,
    DraftModule,
    ApplicationModule,
    BillingModule,
    EmailModule,
    AIModule,
    QueueModule,
  ],
})
export class AppModule {}
