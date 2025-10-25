import { Response } from 'express';
import { AuthRequest } from '../middleware/auth.middleware';
import { PrivyClient } from '@privy-io/server-auth';
import prisma from '../config/prisma';

const privy = new PrivyClient(
  process.env.PRIVY_APP_ID || '',
  process.env.PRIVY_APP_SECRET || ''
);

export class AuthController {
  /**
   * Handle Privy login - create or update user in database
   */
  async privyLogin(req: AuthRequest, res: Response): Promise<void> {
    try {
      const { authToken } = req.body;

      if (!authToken) {
        res.status(400).json({
          error: {
            code: 'MISSING_TOKEN',
            message: 'Authentication token is required'
          }
        });
        return;
      }

      // Verify Privy token
      const verifiedClaims = await privy.verifyAuthToken(authToken);
      
      if (!verifiedClaims || !verifiedClaims.userId) {
        res.status(401).json({
          error: {
            code: 'INVALID_TOKEN',
            message: 'Invalid authentication token'
          }
        });
        return;
      }

      // Get user details from Privy
      const privyUser = await privy.getUser(verifiedClaims.userId);

      if (!privyUser) {
        res.status(404).json({
          error: {
            code: 'USER_NOT_FOUND',
            message: 'User not found in Privy'
          }
        });
        return;
      }

      // Extract wallet address
      const walletAddress = privyUser.wallet?.address || 
                           privyUser.linkedAccounts?.find(acc => acc.type === 'wallet')?.address;

      if (!walletAddress) {
        res.status(400).json({
          error: {
            code: 'NO_WALLET',
            message: 'No wallet associated with this account'
          }
        });
        return;
      }

      const email = privyUser.email?.address;
      const name = privyUser.email?.address?.split('@')[0] || 'User';

      // Check if user exists in database, create or update
      const user = await prisma.user.upsert({
        where: { privyId: verifiedClaims.userId },
        update: {
          walletAddress,
          email,
        },
        create: {
          privyId: verifiedClaims.userId,
          walletAddress,
          email,
          name,
        },
      });

      // Return user data
      res.status(200).json({
        user: {
          id: user.id,
          privy_id: user.privyId,
          wallet_address: user.walletAddress,
          email: user.email,
          name: user.name,
          created_at: user.createdAt,
          total_invested: user.totalInvested.toNumber(),
          portfolio_value: user.portfolioValue.toNumber(),
          total_commissions_earned: user.totalCommissionsEarned.toNumber()
        },
        authToken // Return the same token for client to store
      });
      return;

    } catch (error: any) {
      console.error('Privy login error:', error);
      res.status(500).json({
        error: {
          code: 'LOGIN_FAILED',
          message: error.message || 'Failed to authenticate with Privy'
        }
      });
      return;
    }
  }

  /**
   * Logout user
   */
  async logout(_req: AuthRequest, res: Response): Promise<void> {
    try {
      // Optional: Add any cleanup logic here
      res.status(200).json({
        message: 'Logged out successfully'
      });
      return;
    } catch (error: any) {
      res.status(500).json({
        error: {
          code: 'LOGOUT_FAILED',
          message: error.message
        }
      });
      return;
    }
  }

  /**
   * Verify authentication token
   */
  async verify(req: AuthRequest, res: Response): Promise<void> {
    try {
      if (!req.user) {
        res.status(401).json({
          error: {
            code: 'UNAUTHORIZED',
            message: 'Not authenticated'
          }
        });
        return;
      }

      // Get user from database
      const user = await prisma.user.findUnique({
        where: { privyId: req.user.privyId },
      });

      if (!user) {
        res.status(404).json({
          error: {
            code: 'USER_NOT_FOUND',
            message: 'User not found in database'
          }
        });
        return;
      }

      res.status(200).json({
        user: {
          id: user.id,
          privy_id: user.privyId,
          wallet_address: user.walletAddress,
          email: user.email,
          name: user.name,
          created_at: user.createdAt,
          total_invested: user.totalInvested.toNumber(),
          portfolio_value: user.portfolioValue.toNumber(),
          total_commissions_earned: user.totalCommissionsEarned.toNumber()
        }
      });
      return;

    } catch (error: any) {
      res.status(500).json({
        error: {
          code: 'VERIFICATION_FAILED',
          message: error.message
        }
      });
      return;
    }
  }
}
