# AI Job Agent Backend

Production-ready NestJS backend for AI Job Agent SaaS platform.

## Tech Stack

- **NestJS** (latest) - Progressive Node.js framework
- **PostgreSQL** - Primary database with pgvector extension
- **TypeORM** - ORM for database operations
- **Redis** - Caching, rate limiting, and queues
- **BullMQ** - Job queue management
- **JWT** - Authentication with refresh token rotation
- **Stripe** - Payment processing
- **Argon2** - Password hashing
- **Helmet** - Security headers
- **Class-validator** - Request validation

## Project Structure

```
src/
├── auth/              # Authentication module (JWT, refresh tokens)
├── user/              # User management
├── job/               # Job postings
├── match/             # AI job matches
├── draft/             # Draft applications
├── application/       # Submitted applications
├── billing/           # Stripe integration
├── email/             # Email utilities (disposable blocking)
├── ai/                # AI provider interface & circuit breaker
├── queue/             # BullMQ configuration
├── common/            # Shared guards, filters, interceptors
├── config/            # Configuration & env validation
└── database/          # TypeORM configuration & migrations
```

## Features

### Security
- JWT authentication with refresh token rotation
- AES-256-GCM encryption utility
- SSRF protection (SafeUrlFetcher)
- Disposable email blocking
- Rate limiting (Redis-based)
- Helmet security headers
- Global exception filter

### Guards & Middleware
- JWT Auth Guard
- Tier Guard (subscription-based access control)
- Rate Limit Guard
- Disposable Email Middleware

### Interceptors
- Logging Interceptor
- Cost Tracking Interceptor (stub)

### Services
- Circuit Breaker (Redis-based)
- Safe URL Fetcher (SSRF protection)
- Stripe Webhook Controller (signature verification)

## Getting Started

### Prerequisites

- Node.js 20+
- PostgreSQL 16+ (with pgvector extension)
- Redis 7+

### Installation

```bash
# Install dependencies
npm install

# Copy environment file
cp .env.example .env

# Update .env with your configuration
```

### Environment Variables

See `.env.example` for all required environment variables.

Key variables:
- `DATABASE_*` - PostgreSQL connection
- `REDIS_*` - Redis connection
- `JWT_ACCESS_SECRET` - Min 32 characters
- `JWT_REFRESH_SECRET` - Min 32 characters
- `STRIPE_SECRET_KEY` - Stripe API key
- `STRIPE_WEBHOOK_SECRET` - Stripe webhook secret
- `ENCRYPTION_KEY` - 64 hex characters (32 bytes)

### Running with Docker

```bash
# Start all services (PostgreSQL + Redis + App)
docker-compose up -d

# View logs
docker-compose logs -f app

# Stop services
docker-compose down
```

### Running Locally

```bash
# Start PostgreSQL and Redis (or use docker-compose for just DB services)
docker-compose up -d postgres redis

# Run migrations
npm run migration:run

# Start development server
npm run start:dev
```

### Database Migrations

```bash
# Generate migration
npm run migration:generate -- -n MigrationName

# Run migrations
npm run migration:run

# Revert migration
npm run migration:revert
```

## API Structure

All endpoints are prefixed with `/api/v1` (configurable via `API_PREFIX`).

### Authentication

- Protected routes require `Authorization: Bearer <token>` header
- Use `@Public()` decorator to bypass authentication
- Use `@RequireTier('pro')` to enforce subscription tiers

### Webhooks

- Stripe webhooks: `POST /api/v1/billing/webhooks/stripe`
  - Requires Stripe signature header
  - Raw body enabled for signature verification

## Development

### Code Style

- Strict TypeScript mode enabled
- ESLint + Prettier configured
- No `any` types allowed

### Testing

```bash
# Unit tests
npm run test

# E2E tests
npm run test:e2e

# Test coverage
npm run test:cov
```

## Production Deployment

1. Set all environment variables
2. Generate encryption key: `openssl rand -hex 32`
3. Build Docker image: `docker build -t ai-job-agent-backend .`
4. Run migrations: `npm run migration:run`
5. Start application: `docker-compose up -d`

## Security Notes

- All passwords hashed with Argon2
- JWT tokens expire (15m access, 7d refresh)
- Refresh token rotation implemented
- SSRF protection on URL fetching
- Rate limiting per IP/user
- Circuit breaker prevents cascading failures
- Stripe webhook signature verification

## License

UNLICENSED
