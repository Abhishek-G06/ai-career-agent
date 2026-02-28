import { Module, NestModule, MiddlewareConsumer } from '@nestjs/common';
import { DisposableEmailMiddleware } from './middleware/disposable-email.middleware';

@Module({
  providers: [DisposableEmailMiddleware],
  exports: [DisposableEmailMiddleware],
})
export class EmailModule implements NestModule {
  configure(consumer: MiddlewareConsumer): void {
    // Apply disposable email blocking to registration/login routes
    consumer
      .apply(DisposableEmailMiddleware)
      .forRoutes('auth/register', 'auth/login');
  }
}
