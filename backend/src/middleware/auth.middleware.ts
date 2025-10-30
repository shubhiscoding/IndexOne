import { Request, Response, NextFunction } from 'express';
import { PrivyClient } from '@privy-io/server-auth';

const privy = new PrivyClient(
  process.env.PRIVY_APP_ID || '',
  process.env.PRIVY_APP_SECRET || ''
);

export interface AuthRequest extends Request {
  user?: {
    id: string;
    privyId: string;
    walletAddress: string;
    email?: string;
    walletId: string;
  };
}

/**
 * Middleware to verify Privy authentication token
 */
export const authenticatePrivy = async (
  req: AuthRequest,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      res.status(401).json({
        error: {
          code: 'UNAUTHORIZED',
          message: 'No authentication token provided'
        }
      });
      return;
    }

    const token = authHeader.substring(7);

    // Verify Privy token
    const verifiedClaims = await privy.verifyAuthToken(token);
    
    if (!verifiedClaims || !verifiedClaims.userId) {
      res.status(401).json({
        error: {
          code: 'UNAUTHORIZED',
          message: 'Invalid authentication token'
        }
      });
      return;
    }

    // Get user from Privy
    const privyUser = await privy.getUser(verifiedClaims.userId);

    if (!privyUser) {
      res.status(401).json({
        error: {
          code: 'UNAUTHORIZED',
          message: 'User not found'
        }
      });
      return;
    }

    // Extract wallet address (first embedded wallet)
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

    // Attach user info to request
    req.user = {
      id: verifiedClaims.userId,
      privyId: verifiedClaims.userId,
      walletAddress,
      email: privyUser.email?.address,
      walletId: privyUser.wallet?.id!
    };

    next();
    return;
  } catch (error: any) {
    console.error('Authentication error:', error);
    res.status(401).json({
      error: {
        code: 'UNAUTHORIZED',
        message: 'Authentication failed'
      }
    });
    return;
  }
};

/**
 * Optional authentication - doesn't fail if no token provided
 */
export const optionalAuth = async (
  req: AuthRequest,
  _res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      next();
      return;
    }

    const token = authHeader.substring(7);
    const verifiedClaims = await privy.verifyAuthToken(token);
    
    if (verifiedClaims && verifiedClaims.userId) {
      const privyUser = await privy.getUser(verifiedClaims.userId);
      const walletAddress = privyUser?.wallet?.address || 
                           privyUser?.linkedAccounts?.find(acc => acc.type === 'wallet')?.address;

      if (walletAddress) {
        req.user = {
          id: verifiedClaims.userId,
          privyId: verifiedClaims.userId,
          walletAddress,
          email: privyUser?.email?.address,
          walletId: privyUser?.wallet?.id!
        };
      }
    }

    next();
    return;
  } catch (error) {
    // Silently fail for optional auth
    next();
    return;
  }
};
