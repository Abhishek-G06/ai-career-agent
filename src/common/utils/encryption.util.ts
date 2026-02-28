import { createCipheriv, createDecipheriv, randomBytes, scryptSync } from 'crypto';
import { ConfigService } from '../../config/config.service';

/**
 * AES-256-GCM Encryption Utility
 * Provides secure encryption/decryption for sensitive data
 * Uses AES-256-GCM algorithm with authenticated encryption
 */
export class EncryptionUtil {
  private readonly algorithm = 'aes-256-gcm';
  private readonly keyLength = 32; // 32 bytes for AES-256
  private readonly ivLength = 16; // 16 bytes for GCM
  private readonly saltLength = 64;
  private readonly tagLength = 16;

  constructor(private readonly encryptionKey: string) {
    if (!encryptionKey || encryptionKey.length !== 64) {
      throw new Error('Encryption key must be 64 hex characters (32 bytes)');
    }
  }

  /**
   * Encrypts data using AES-256-GCM
   * Returns base64 encoded string: iv:tag:encryptedData
   */
  encrypt(plaintext: string): string {
    const key = Buffer.from(this.encryptionKey, 'hex');
    const iv = randomBytes(this.ivLength);
    const cipher = createCipheriv(this.algorithm, key, iv);

    let encrypted = cipher.update(plaintext, 'utf8', 'base64');
    encrypted += cipher.final('base64');

    const tag = cipher.getAuthTag();

    // Format: iv:tag:encryptedData (all base64)
    return `${iv.toString('base64')}:${tag.toString('base64')}:${encrypted}`;
  }

  /**
   * Decrypts data encrypted with AES-256-GCM
   * Expects format: iv:tag:encryptedData
   */
  decrypt(ciphertext: string): string {
    const parts = ciphertext.split(':');
    if (parts.length !== 3) {
      throw new Error('Invalid ciphertext format');
    }

    const [ivBase64, tagBase64, encrypted] = parts;
    const key = Buffer.from(this.encryptionKey, 'hex');
    const iv = Buffer.from(ivBase64, 'base64');
    const tag = Buffer.from(tagBase64, 'base64');

    const decipher = createDecipheriv(this.algorithm, key, iv);
    decipher.setAuthTag(tag);

    let decrypted = decipher.update(encrypted, 'base64', 'utf8');
    decrypted += decipher.final('utf8');

    return decrypted;
  }
}
