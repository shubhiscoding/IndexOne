import { Response } from 'express';
import { AuthRequest } from '../middleware/auth.middleware';
import prisma from '../config/prisma';
import { MiniUser } from '../models/miniUser';
import { searchWalletAssets } from '../lib/helius';

export class UserController {
  /**
   * GET /api/user/me
   * Get current user profile
   */
  async getCurrentUser(req: AuthRequest, res: Response): Promise<void> {
    try {
      if (!req.user?.privyId) {
        res.status(401).json({ error: { code: 'UNAUTHORIZED', message: 'Not authenticated' } });
        return;
      }

      const user = await prisma.user.findUnique({ where: { privyId: req.user.privyId } });
      if (!user) {
        res.status(404).json({ error: { code: 'USER_NOT_FOUND', message: 'User not found' } });
        return;
      }

      res.json({
        id: user.id,
        privy_id: user.privyId,
        wallet_address: user.walletAddress,
        email: user.email,
        name: user.name,
        created_at: user.createdAt,
        total_invested: user.totalInvested.toNumber(),
        portfolio_value: user.portfolioValue.toNumber(),
        total_commissions_earned: user.totalCommissionsEarned.toNumber()
      });
      return;
    } catch (error: any) {
      console.error('Get current user error:', error);
      res.status(500).json({ error: { code: 'FETCH_FAILED', message: error.message } });
      return;
    }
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

  // USDC Balance endpoint - fetches fresh data from Helius
  async getUSDCBalance(req: AuthRequest, res: Response) {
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
    const usdcBalance = fungibleTokens.find(token => token.id === "EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v");

    if(!usdcBalance){
      res.json({
        usdcBalance: 0,
      });
      return;
    }

    res.json({
      usdcBalance: usdcBalance.token_info.balance / 10**6,
    });
    return;
  }

  /**
   * PUT /api/user/me
   * Update current user profile
   */
  async updateUser(req: AuthRequest, res: Response): Promise<void> {
    try {
      if (!req.user?.privyId) {
        res.status(401).json({ error: { code: 'UNAUTHORIZED', message: 'Not authenticated' } });
        return;
      }

      const { name, email } = req.body as { name?: string; email?: string };

      if (!name && !email) {
        res.status(400).json({ error: { code: 'NO_UPDATES', message: 'No fields to update' } });
        return;
      }

      const user = await prisma.user.update({
        where: { privyId: req.user.privyId },
        data: {
          ...(name !== undefined ? { name } : {}),
          ...(email !== undefined ? { email } : {}),
        },
      });

      res.json({
        id: user.id,
        privy_id: user.privyId,
        wallet_address: user.walletAddress,
        email: user.email,
        name: user.name,
        created_at: user.createdAt,
        total_invested: user.totalInvested.toNumber(),
        portfolio_value: user.portfolioValue.toNumber(),
        total_commissions_earned: user.totalCommissionsEarned.toNumber()
      });
      return;
    } catch (error: any) {
      console.error('Update user error:', error);
      res.status(500).json({ error: { code: 'UPDATE_FAILED', message: error.message } });
      return;
    }
  }
}
