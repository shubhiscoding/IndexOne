import { Response } from 'express';
import { AuthRequest } from '../middleware/auth.middleware';
import { MiniUser } from '../models/miniUser';
import { searchWalletAssets } from '../lib/helius';

export class DashboardController {
  /**
   * GET /api/dashboard/creator
   * Get creator statistics for the authenticated user
   */
  async getCreatorStats(_req: AuthRequest, res: Response): Promise<void> {
    // TODO: Implement with Prisma aggregations
    res.status(501).json({ error: { code: 'NOT_IMPLEMENTED', message: 'getCreatorStats not implemented yet' } });
    return;
  }

    // Portfolio endpoint - fetches fresh data from Helius
  async getPortfolio(req: AuthRequest, res: Response) {
    // try {
      const userReq = req.user as MiniUser;
      // const userId = userReq.id;
      const walletAddress = userReq.walletAddress;
      const HELIUS_API_KEY = process.env.HELIUS_API_KEY;

      if(!walletAddress || !HELIUS_API_KEY){
        res.status(400).json({ error: { code: 'BAD_REQUEST', message: 'Missing wallet address or API key' } });
        return;
      }


    const { fungibleTokens } = await searchWalletAssets(walletAddress);
    const totalValue = fungibleTokens.reduce((sum, token) => sum + token.token_info.price_info.total_price, 0);

    res.json({
      tokens: fungibleTokens,
      totalValue,
    });
    return;
  }
}
