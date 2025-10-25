import { Response, Request } from 'express';
import { JupiterService } from '../services/jupiter.service';

export class TokenController {
  /**
   * GET /api/tokens/search?query=SOL
   * Search for tokens using Jupiter API
   */
  async searchTokens(req: Request, res: Response): Promise<void> {
    try {
      const { query } = req.query;

      if (!query || typeof query !== 'string') {
        res.status(400).json({
          error: {
            code: 'MISSING_QUERY',
            message: 'Query parameter is required'
          }
        });
        return;
      }

      const tokens = await JupiterService.searchTokens(query);

      res.json(tokens.map(token => ({
        mint_address: token.address,
        symbol: token.symbol,
        name: token.name,
        decimals: token.decimals,
        logo_uri: token.logoURI,
        tags: token.tags,
        daily_volume: token.daily_volume
      })));
      return;
    } catch (error: any) {
      console.error('Search tokens error:', error);
      res.status(500).json({
        error: {
          code: 'SEARCH_FAILED',
          message: error.message
        }
      });
      return;
    }
  }

  /**
   * GET /api/tokens/popular
   * Get popular/whitelisted tokens for index creation
   */
  async getPopularTokens(_req: Request, res: Response): Promise<void> {
    try {
      const tokens = await JupiterService.getPopularTokens();

      res.json(tokens.map(token => ({
        mint_address: token.address,
        symbol: token.symbol,
        name: token.name,
        decimals: token.decimals,
        logo_uri: token.logoURI,
        tags: token.tags,
        daily_volume: token.daily_volume
      })));
      return;
    } catch (error: any) {
      console.error('Get popular tokens error:', error);
      res.status(500).json({
        error: {
          code: 'FETCH_FAILED',
          message: error.message
        }
      });
      return;
    }
  }

  /**
   * GET /api/tokens/:mintAddress
   * Get detailed information about a specific token by mint address
   */
  async getTokenDetail(req: Request, res: Response): Promise<void> {
    try {
      const { mintAddress } = req.params;

      const token = await JupiterService.getToken(mintAddress);

      if (!token) {
        res.status(404).json({
          error: {
            code: 'NOT_FOUND',
            message: 'Token not found'
          }
        });
        return;
      }

      res.json({
        mint_address: token.address,
        symbol: token.symbol,
        name: token.name,
        decimals: token.decimals,
        logo_uri: token.logoURI,
        tags: token.tags,
        daily_volume: token.daily_volume
      });
      return;
    } catch (error: any) {
      console.error('Get token detail error:', error);
      res.status(500).json({
        error: {
          code: 'FETCH_FAILED',
          message: error.message
        }
      });
      return;
    }
  }
}
