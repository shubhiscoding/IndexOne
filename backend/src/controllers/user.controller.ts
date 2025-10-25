import { Response } from 'express';
import { AuthRequest } from '../middleware/auth.middleware';
import prisma from '../config/prisma';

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
