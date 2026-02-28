import { Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '../../config/config.service';
import * as argon2 from 'argon2';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { RefreshToken } from '../entities/refresh-token.entity';
import { User } from '../../user/entities/user.entity';
import { ConflictException } from '@nestjs/common';

export interface TokenPayload {
  sub: string;
  email: string;
  tier: string;
}

export interface TokenPair {
  accessToken: string;
  refreshToken: string;
}

/**
 * Auth Service
 * Handles JWT token generation, refresh token rotation, and password hashing
 */
@Injectable()
export class AuthService {
  constructor(
    private readonly jwtService: JwtService,
    private readonly configService: ConfigService,
    @InjectRepository(RefreshToken)
    private readonly refreshTokenRepository: Repository<RefreshToken>,
    @InjectRepository(User)
    private readonly userRepository: Repository<User>,
  ) {}

  async register(dto: { email: string; password: string }) {
    const hashedPassword = await this.hashPassword(dto.password);
  
    try {
      const user = await this.userRepository.save({
        email: dto.email,
        passwordHash: hashedPassword,
        tier: 'free',
      });
  
      return this.generateTokenPair({
        sub: user.id,
        email: user.email,
        tier: user.tier,
      });
  
    } catch (error: any) {
      // PostgreSQL unique constraint violation
      if (error.code === '23505') {
        throw new ConflictException('Email already registered');
      }
  
      throw error; // rethrow unknown errors
    }
  }

  async login(dto: { email: string; password: string }) {
    const user = await this.userRepository.findOne({
      where: { email: dto.email },
    });
  
    if (!user) {
      throw new UnauthorizedException('Invalid credentials');
    }
  
    const isValid = await this.verifyPassword(
      user.passwordHash,
      dto.password,
    );
  
    if (!isValid) {
      throw new UnauthorizedException('Invalid credentials');
    }
  
    return this.generateTokenPair({
      sub: user.id,
      email: user.email,
      tier: user.tier,
    });
  }

  async refresh(refreshToken: string) {
    const decoded = this.jwtService.verify(refreshToken, {
      secret: this.configService.jwt.refreshSecret,
    });
  
    const user = await this.userRepository.findOne({
      where: { id: decoded.sub },
    });
  
    if (!user) {
      throw new UnauthorizedException();
    }
  
    return this.refreshAccessToken(refreshToken, {
      sub: user.id,
      email: user.email,
      tier: user.tier,
    });
  }

  async logout(refreshToken: string) {
    await this.revokeRefreshToken(refreshToken);
  }

  /**
   * Hashes password using Argon2
   */
  async hashPassword(password: string): Promise<string> {
    return argon2.hash(password);
  }

  /**
   * Verifies password against hash
   */
  async verifyPassword(hash: string, password: string): Promise<boolean> {
    return argon2.verify(hash, password);
  }

  /**
   * Generates access and refresh token pair
   */
  async generateTokenPair(payload: TokenPayload): Promise<TokenPair> {
    const accessToken = this.jwtService.sign(payload, {
      secret: this.configService.jwt.accessSecret,
      expiresIn: this.configService.jwt.accessExpiresIn,
    });

    const refreshToken = this.jwtService.sign(
      { sub: payload.sub },
      {
        secret: this.configService.jwt.refreshSecret,
        expiresIn: this.configService.jwt.refreshExpiresIn,
      },
    );

    // Store refresh token with rotation support
    await this.storeRefreshToken(payload.sub, refreshToken);

    return { accessToken, refreshToken };
  }

  /**
   * Refreshes access token using refresh token
   * Implements refresh token rotation for security
   */
  async refreshAccessToken(
    refreshToken: string,
    userPayload: TokenPayload,
  ): Promise<TokenPair> {
    try {
      // Verify refresh token
      const decoded = this.jwtService.verify(refreshToken, {
        secret: this.configService.jwt.refreshSecret,
      });

      // Check if refresh token exists in database
      const storedToken = await this.refreshTokenRepository.findOne({
        where: {
          userId: decoded.sub,
          token: refreshToken,
          revoked: false,
        },
      });

      if (!storedToken) {
        throw new UnauthorizedException('Invalid refresh token');
      }

      // Revoke old refresh token (rotation)
      storedToken.revoked = true;
      await this.refreshTokenRepository.save(storedToken);

      // Generate new token pair
      return this.generateTokenPair(userPayload);
    } catch (error) {
      throw new UnauthorizedException('Invalid or expired refresh token');
    }
  }

  /**
   * Stores refresh token in database
   */
  private async storeRefreshToken(userId: string, token: string): Promise<void> {
    const refreshToken = this.refreshTokenRepository.create({
      userId,
      token,
      expiresAt: new Date(
        Date.now() + this.parseExpiration(this.configService.jwt.refreshExpiresIn),
      ),
    });

    await this.refreshTokenRepository.save(refreshToken);
  }

  /**
   * Revokes a refresh token
   */
  async revokeRefreshToken(token: string): Promise<void> {
    const storedToken = await this.refreshTokenRepository.findOne({
      where: { token },
    });

    if (storedToken) {
      storedToken.revoked = true;
      await this.refreshTokenRepository.save(storedToken);
    }
  }

  /**
   * Revokes all refresh tokens for a user
   */
  async revokeAllUserTokens(userId: string): Promise<void> {
    await this.refreshTokenRepository.update(
      { userId, revoked: false },
      { revoked: true },
    );
  }

  /**
   * Parses expiration string (e.g., "7d", "15m") to milliseconds
   */
  private parseExpiration(expiresIn: string): number {
    const match = expiresIn.match(/^(\d+)([smhd])$/);
    if (!match) {
      return 7 * 24 * 60 * 60 * 1000; // Default 7 days
    }

    const value = parseInt(match[1], 10);
    const unit = match[2];

    const multipliers: Record<string, number> = {
      s: 1000,
      m: 60 * 1000,
      h: 60 * 60 * 1000,
      d: 24 * 60 * 60 * 1000,
    };

    return value * (multipliers[unit] || multipliers.d);
  }
}
