import {
  Injectable,
  BadRequestException,
} from '@nestjs/common';
import dns from 'dns/promises';
import net from 'net';

@Injectable()
export class SafeUrlFetcher {
  private readonly allowedProtocols = ['https:'];

  private readonly blockedPorts = new Set([
    22,    // SSH
    2375,  // Docker
    2376,
    3306,  // MySQL
    5432,  // Postgres
    6379,  // Redis
    27017, // Mongo
  ]);

  async validateAndResolve(url: string): Promise<URL> {
    let parsed: URL;

    try {
      parsed = new URL(url);
    } catch {
      throw new BadRequestException('Invalid URL format');
    }

    // 1️⃣ Protocol enforcement
    if (!this.allowedProtocols.includes(parsed.protocol)) {
      throw new BadRequestException('Only HTTPS protocol is allowed');
    }

    // 2️⃣ Port validation
    const port = parsed.port
      ? Number(parsed.port)
      : 443;

    if (this.blockedPorts.has(port)) {
      throw new BadRequestException('Access to restricted ports is not allowed');
    }

    const hostname = parsed.hostname;

    // 3️⃣ Direct IP block
    if (net.isIP(hostname)) {
      if (this.isPrivateIP(hostname)) {
        throw new BadRequestException('Access to private IP addresses is not allowed');
      }
    }

    // 4️⃣ DNS resolution (DNS rebinding protection)
    const addresses = await dns.lookup(hostname, { all: true });

    for (const addr of addresses) {
      if (this.isPrivateIP(addr.address)) {
        throw new BadRequestException('Resolved to private/internal IP address');
      }
    }

    return parsed;
  }

  private isPrivateIP(ip: string): boolean {
    // IPv4
    if (ip.startsWith('10.')) return true;
    if (ip.startsWith('192.168.')) return true;
    if (ip.startsWith('169.254.')) return true;

    const parts = ip.split('.');
    if (parts.length === 4) {
      const first = Number(parts[0]);
      const second = Number(parts[1]);
      if (first === 172 && second >= 16 && second <= 31) {
        return true;
      }
    }

    // IPv6 checks
    if (ip === '::1') return true;              // loopback
    if (ip.startsWith('fc') || ip.startsWith('fd')) return true; // unique local
    if (ip.startsWith('fe80')) return true;     // link-local

    return false;
  }

  async fetch(url: string): Promise<string> {
    const validated = await this.validateAndResolve(url);
  
    try {
      const response = await fetch(validated.toString(), {
        method: 'GET',
        headers: {
          'User-Agent': 'AI-Job-Agent-Backend/1.0',
        },
        redirect: 'manual',
      });
  
      if (response.status >= 300 && response.status < 400) {
        const location = response.headers.get('location');
        if (!location) {
          throw new BadRequestException('Invalid redirect');
        }
  
        const redirectedUrl = new URL(location, validated);
        await this.validateAndResolve(redirectedUrl.toString());
  
        return this.fetch(redirectedUrl.toString());
      }
  
      if (!response.ok) {
        throw new BadRequestException('Failed to fetch URL');
      }
  
      return await response.text();
  
    } catch (err) {
      throw new BadRequestException(
        `Error fetching URL`
      );
    }
  }
}