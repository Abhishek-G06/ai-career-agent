/**
 * AI Provider Interface
 * Defines the contract for AI service providers
 * Implementations should handle API communication, error handling, and rate limiting
 */
export interface AIProvider {
  /**
   * Generates text completion based on prompt
   */
  generateText(prompt: string, options?: AIProviderOptions): Promise<string>;

  /**
   * Generates embeddings for text
   */
  generateEmbedding(text: string): Promise<number[]>;

  /**
   * Checks if the provider is available (circuit breaker check)
   */
  isAvailable(): Promise<boolean>;
}

export interface AIProviderOptions {
  maxTokens?: number;
  temperature?: number;
  model?: string;
  [key: string]: unknown;
}
