import { NestFactory } from '@nestjs/core';
import { ValidationPipe } from '@nestjs/common';
import { ConfigService } from './config/config.service';
import { AppModule } from './app.module';
import helmet from 'helmet';
import cookieParser from 'cookie-parser';

/**
 * Bootstrap function
 * Configures NestJS application with security middleware, validation, and CORS
 */
async function bootstrap(): Promise<void> {
  const app = await NestFactory.create(AppModule, {
    rawBody: true, // Enable raw body for Stripe webhook signature verification
  });

  const configService = app.get(ConfigService);

  // Cookie parser
  app.use(cookieParser());

  // Security: Helmet for HTTP headers
  app.use(helmet());

  // CORS configuration
  app.enableCors({
    origin: configService.nodeEnv === 'production' 
      ? process.env.CORS_ORIGIN?.split(',') || []
      : true,
    credentials: true,
  });

  // Global validation pipe
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
      transformOptions: {
        enableImplicitConversion: true,
      },
    }),
  );

  // API prefix
  app.setGlobalPrefix(configService.apiPrefix);

  const port = configService.port;
  await app.listen(port);

  console.log(`Application is running on: http://localhost:${port}/${configService.apiPrefix}`);
}

bootstrap();
