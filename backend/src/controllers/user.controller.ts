import { Response } from 'express';
import { AuthRequest } from '../middleware/auth.middleware';
import prisma from '../config/prisma';
import { MiniUser } from '../models/miniUser';
import { searchWalletAssets } from '../lib/helius';
import {PrivyClient, verifyAuthToken} from '@privy-io/node';
import { privy } from './auth.controller';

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

  // SOL Gas Balance endpoint - calculates SOL reserved for gas
  async getSolGasBalance(req: AuthRequest, res: Response) {
    const userReq = req.user as MiniUser;
    const walletAddress = userReq.walletAddress;
    const userId = userReq.id;
    const HELIUS_API_KEY = process.env.HELIUS_API_KEY;

    if(!walletAddress || !HELIUS_API_KEY){
      res.status(400).json({ error: { code: 'BAD_REQUEST', message: 'Missing wallet address or API key' } });
      return;
    }

    const SOL_MINT = "So11111111111111111111111111111111111111112";

    // Get total SOL in wallet
    const { fungibleTokens } = await searchWalletAssets(walletAddress);
    let totalSolInWallet = 0;
    
    for (const token of fungibleTokens) {
      if(token.id === SOL_MINT){
        totalSolInWallet = token.token_info.balance / 10**9; // SOL has 9 decimals
      }
    }

    // Get total SOL purchased through investments
    const investments = await prisma.investment.findMany({
      where: { userId: userId },
      select: { solPurchased: true },
    });

    const totalSolPurchased = investments.reduce(
      (sum, inv) => sum + Number(inv.solPurchased),
      0
    );

    // Calculate available gas SOL
    const solReservedForGas = totalSolInWallet - totalSolPurchased;

    res.json({
      totalSolInWallet,
      totalSolPurchased,
      solReservedForGas: Math.max(0, solReservedForGas), // Ensure non-negative
    });
    return;
  }

  /**
   * GET /api/user/investments
   * Get user's investments with current values
   */
  async getInvestments(req: AuthRequest, res: Response): Promise<void> {
    try {
      if (!req.user?.id) {
        res.status(401).json({ error: { code: 'UNAUTHORIZED', message: 'Not authenticated' } });
        return;
      }

      const investments = await prisma.investment.findMany({
        where: { userId: req.user.id },
        include: {
          index: {
            select: {
              id: true,
              name: true,
            },
          },
          tokens: {
            select: {
              tokenMintAddress: true,
              amount: true,
              purchasePrice: true,
            },
          },
        },
        orderBy: { investedAt: 'desc' },
      });

      const investmentsData = investments.map((inv) => {
        const investedAmount = inv.amount.toNumber();
        
        // Calculate current value based on token holdings
        // For now, use invested amount as current value (TODO: fetch real-time prices)
        const currentValue = investedAmount; // Placeholder until we integrate price feeds
        
        const roiPercentage = investedAmount > 0 
          ? ((currentValue - investedAmount) / investedAmount) * 100 
          : 0;

        return {
          id: inv.id,
          index_id: inv.indexId,
          index_name: inv.index.name,
          amount: investedAmount,
          current_value: currentValue,
          roi_percentage: roiPercentage,
          invested_at: inv.investedAt,
        };
      });

      res.json({ investments: investmentsData });
      return;
    } catch (error: any) {
      console.error('Get investments error:', error);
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

  async getPrivateKey(req: AuthRequest, res: Response): Promise<void> {
    try {
      const user = req.user as MiniUser;
      if (!user?.privyId) {
        res.status(401).json({ error: { code: 'UNAUTHORIZED', message: 'Not authenticated' } });
        return;
      }

      if(!user || !user.walletId){
        res.status(400).json({ error: { code: 'BAD_REQUEST', message: 'User not found' } });
        return;
      }
      if(!user.walletId){
        res.status(400).json({ error: { code: 'BAD_REQUEST', message: 'User wallet not found' }})
      }
      if(!req.headers.authorization){
        res.status(404).json({error: "No authorization token provided"})
        return;
      }
      const verificationKey = await privy.getVerificationKey();
      const privyNode = new PrivyClient({
        appId: process.env.PRIVY_APP_ID!,
        appSecret: process.env.PRIVY_APP_SECRET!,
      });

      await privyNode.wallets().update(user.walletId, {
        authorization_context:{
          
        }
      })
      
      // const userAuth = await privy.verifyAuthToken(req.headers.authorization as string);
      const token = req.headers.authorization.replace("Bearer ", "");
      console.log(token);
      const userAuth = await privy.verifyAuthToken(token);
      console.log(userAuth.sessionId);
      const {authorizationKey} = await privy.walletApi.generateUserSigner({
        userJwt: token
      });
      console.log(authorizationKey);
      // const newUser = await privyNode.users()._get(user.privyId as string);
// const outputString = inputString.replace("Bearer ", "");
      const verfied = await verifyAuthToken({
        auth_token: req.headers.authorization.replace("Bearer ", "") as string,
        app_id: process.env.PRIVY_APP_ID!,
        verification_key: verificationKey,
      })
      console.log("==================================");
      console.log(verfied);
      // const authToken = req.headers.authorization.replace("Bearer ", "");
      const {private_key} = await privyNode.wallets().export(
        user.walletId,{}
      );
      if(!private_key){
        res.status(400).json({ error: { code: 'BAD_REQUEST', message: 'User private key not found' }})
      }
      console.log(private_key);
      res.json({ privateKey: private_key });
      return;
    } catch (error: any) {
      console.error('Get private key error:', error);
      res.status(500).json({ error: { code: 'FETCH_FAILED', message: error.message } });
      return;
    }
  }
}
