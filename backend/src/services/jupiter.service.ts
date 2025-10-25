import axios from 'axios';

const JUPITER_API_BASE = 'https://lite-api.jup.ag';

export interface JupiterToken {
  address: string;
  symbol: string;
  name: string;
  decimals: number;
  logoURI?: string;
  tags?: string[];
  daily_volume?: number;
}

export class JupiterService {
  /**
   * Search for tokens by symbol, name, or mint address
   */
  static async searchTokens(query: string): Promise<JupiterToken[]> {
    try {
      const response = await axios.get(`${JUPITER_API_BASE}/tokens/v2/search`, {
        params: { query },
      });
      return response.data || [];
    } catch (error: any) {
      console.error('Jupiter search error:', error.message);
      return [];
    }
  }

  /**
   * Get token information by mint address
   */
  static async getToken(mintAddress: string): Promise<JupiterToken | null> {
    try {
      const tokens = await this.searchTokens(mintAddress);
      return tokens.find(t => t.address === mintAddress) || null;
    } catch (error: any) {
      console.error('Jupiter get token error:', error.message);
      return null;
    }
  }

  /**
   * Get multiple tokens by mint addresses
   */
  static async getTokens(mintAddresses: string[]): Promise<Map<string, JupiterToken>> {
    const tokenMap = new Map<string, JupiterToken>();
    
    // Fetch tokens in parallel
    const promises = mintAddresses.map(async (address) => {
      const token = await this.getToken(address);
      if (token) {
        tokenMap.set(address, token);
      }
    });

    await Promise.all(promises);
    return tokenMap;
  }

  /**
   * Get popular/whitelisted tokens for index creation
   */
  static async getPopularTokens(): Promise<JupiterToken[]> {
    try {
      // Search for popular tokens
      const popularSymbols = ['SOL', 'USDC', 'USDT', 'BONK', 'JUP', 'RAY', 'ORCA', 'MNGO'];
      const allTokens: JupiterToken[] = [];

      for (const symbol of popularSymbols) {
        const tokens = await this.searchTokens(symbol);
        if (tokens.length > 0) {
          // Get the most popular one (usually first result)
          allTokens.push(tokens[0]);
        }
      }

      return allTokens;
    } catch (error: any) {
      console.error('Jupiter popular tokens error:', error.message);
      return [];
    }
  }

  /**
   * Get token price from Jupiter (if available)
   */
  static async getTokenPrice(_mintAddress: string): Promise<number | null> {
    try {
      // Jupiter doesn't provide direct price endpoint in lite API
      // You would need to use Jupiter Price API or integrate with another service
      // For now, return null and handle pricing separately
      return null;
    } catch (error: any) {
      console.error('Jupiter price error:', error.message);
      return null;
    }
  }
}
