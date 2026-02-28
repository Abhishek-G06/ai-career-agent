import { Injectable, NestMiddleware, BadRequestException } from '@nestjs/common';
import { Request, Response, NextFunction } from 'express';

/**
 * Disposable Email Blocking Middleware
 * Blocks common disposable email domains to prevent abuse
 * Can be extended with a database of disposable domains
 */
@Injectable()
export class DisposableEmailMiddleware implements NestMiddleware {
  // Common disposable email domains
  private readonly blockedDomains = new Set([
    '10minutemail.com',
    'tempmail.com',
    'guerrillamail.com',
    'mailinator.com',
    'throwaway.email',
    'temp-mail.org',
    'getnada.com',
    'mohmal.com',
    'yopmail.com',
    'sharklasers.com',
    'grr.la',
    'guerrillamailblock.com',
    'pokemail.net',
    'spam4.me',
    'bccto.me',
    'chammy.info',
    'dispostable.com',
    'emailondeck.com',
    'fakeinbox.com',
    'fakemailgenerator.com',
    'getairmail.com',
    'inboxkitten.com',
    'meltmail.com',
    'mintemail.com',
    'mytrashmail.com',
    'putthisinyourspamdatabase.com',
    'spamgourmet.com',
    'spamhole.com',
    'trashmail.com',
    'trashmailer.com',
  ]);

  use(req: Request, res: Response, next: NextFunction): void {
    const email = req.body?.email;

    if (email && typeof email === 'string') {
      const domain = this.extractDomain(email);

      if (this.blockedDomains.has(domain.toLowerCase())) {
        throw new BadRequestException(
          'Disposable email addresses are not allowed. Please use a permanent email address.',
        );
      }
    }

    next();
  }

  private extractDomain(email: string): string {
    const parts = email.split('@');
    if (parts.length !== 2) {
      return '';
    }
    return parts[1].toLowerCase();
  }
}
