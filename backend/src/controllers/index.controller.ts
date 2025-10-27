import { Response } from 'express';
import { AuthRequest } from '../middleware/auth.middleware';
import { PublicKey, TransactionInstruction, TransactionMessage, VersionedTransaction } from '@solana/web3.js';
import { getRecentBlockhash, searchWalletAssets } from '../lib/helius';
import { privy } from './auth.controller';
import prisma from '../config/prisma';

export class IndexController {
  /**
   * GET /api/indexes
   * Get all published indexes
   */
  async getIndexes(_req: AuthRequest, res: Response): Promise<void> {
    // TODO: Implement with Prisma + Jupiter token data
    const indexes = await prisma.index.findMany({
      where: {
        isPublished: true,
      },
    });
    
    res.status(200).json({ indexes });
    return;
  }

  /**
   * GET /api/indexes/:id
   * Get detailed information about a specific index
   */
  async getIndexDetail(req: AuthRequest, res: Response): Promise<void> {
    // TODO: Implement with Prisma + Jupiter token data
    const { id } = req.params;
    const index = await prisma.index.findUnique({
      where: {
        id,
      },
    });
    res.status(200).json({ index });
    return;
  }

  /**
   * POST /api/indexes
   * Create a new index
   */
  async createIndex(req: AuthRequest, res: Response): Promise<void> {
    // TODO: Implement with Prisma
    const { user } = req;
    const { index } = req.body; 
    console.log(index);
    if(!user){
      res.status(400).json({ error: { code: 'INVALID_INPUT', message: 'No user provided' } });
      return;
    }

    const { tokens, investmentAmount }: {
      tokens: { mintAddress: string, symbol: string, name: string, allocation: number }[],
      investmentAmount: number
    } = index;

    if(!tokens || tokens.length === 0) {
      res.status(400).json({ error: { code: 'INVALID_INPUT', message: 'No tokens provided' } });
      return;
    }

    const { fungibleTokens } = await searchWalletAssets(user.walletAddress);

    let tokenBal = 0;

    for (const token of fungibleTokens) {
      if(token.id === "EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v"){
        const val = token.token_info.balance / 10**6;
        tokenBal = val;
      }
    }

    if(tokenBal < investmentAmount){
      res.status(400).json({ error: { code: 'INVALID_INPUT', message: 'Insufficient balance' } });
      return;
    }

    // Check if investment involves buying SOL and validate gas availability
    const SOL_MINT = "So11111111111111111111111111111111111111112";
    const solToken = tokens.find(t => t.mintAddress === SOL_MINT);
    
    if (solToken) {
      
      // Get total SOL in wallet
      let totalSolInWallet = 0;
      for (const token of fungibleTokens) {
        if(token.id === SOL_MINT){
          totalSolInWallet = token.token_info.balance / 10**9; // SOL has 9 decimals
        }
      }
      
      // Get total SOL purchased through previous investments
      const previousInvestments = await prisma.investment.findMany({
        where: { userId: user.id },
        select: { solPurchased: true },
      });
      
      const totalSolPurchased = previousInvestments.reduce(
        (sum, inv) => sum + Number(inv.solPurchased),
        0
      );
      
      // Calculate available gas SOL
      const availableGasSol = totalSolInWallet - totalSolPurchased;
      
      // Check if there's enough SOL reserved for gas
      if (availableGasSol <= 0) {
        res.status(400).json({ 
          error: { 
            code: 'INSUFFICIENT_GAS', 
            message: 'Insufficient gas. Please add some SOL to your wallet' 
          } 
        });
        return;
      }
    }
    
    const ix: TransactionInstruction[] =[]

    for(const token of tokens) {     
      const url = `https://lite-api.jup.ag/ultra/v1/order?inputMint=EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v&outputMint=${token.mintAddress}&amount=${investmentAmount * (token.allocation/100) * (10**6)}&taker=${user.walletAddress}`;
      try {
        const response = await fetch(url);
        const data = await response.json() as any;

        if(!data || !data.transaction){
          res.status(400).json({ error: { code: 'INVALID_INPUT', message: 'Unable to create transaction' } });
          return;
        }

        if(data.error){
          res.status(400).json({ error: { code: 'INVALID_INPUT', message: data.error } });
          return;
        }  

        const swapTransactionBuf = Buffer.from(data.transaction, 'base64');
        const transaction = VersionedTransaction.deserialize(swapTransactionBuf);
        const resolvedMessage = TransactionMessage.decompile(transaction.message);
        ix.push(...resolvedMessage.instructions);
      } catch (error) {
        console.error(error);
      } 
    }

    const userWallet = await privy.getUserById(user.privyId);
    if(!userWallet || !userWallet.wallet || !userWallet.wallet.id){
      res.status(400).json({ error: { code: 'INVALID_INPUT', message: 'No wallet id found' } });
      return;
    }

    const recentBlockhash = (await getRecentBlockhash()).result.value.blockhash;
      
    const message = new TransactionMessage({
      payerKey: new PublicKey(user.walletAddress),
      instructions: ix,
      recentBlockhash: recentBlockhash,
    });

    const transaction = new VersionedTransaction(message.compileToV0Message());

    const {hash} = await privy.walletApi.solana.signAndSendTransaction({
      walletId: userWallet.wallet.id,
      caip2: 'solana:5eykt4UsFv8P8NJdTREpY1vzqKqZKvdp',
      transaction: transaction,
    });

    console.log(hash);

    // Create new index
    const indexRecord = await prisma.index.create({
      data: {
        name: index.name,
        creatorId: user.id,
        isPublished: index.isPublic || false,
        totalInvested: investmentAmount,
      },
    });

    // Create index allocations
    await prisma.indexAllocation.createMany({
      data: tokens.map(token => ({
        indexId: indexRecord.id,
        tokenMintAddress: token.mintAddress,
        percentage: token.allocation,
      })),
    });

    // Calculate SOL purchased in this investment
    const solPurchased = solToken ? investmentAmount * (solToken.allocation / 100) : 0;

    // Create investment record
    const investment = await prisma.investment.create({
      data: {
        userId: user.id,
        indexId: indexRecord.id,
        amount: investmentAmount,
        solPurchased: solPurchased,
        transactionHash: hash,
      },
    });

    // Update user's total invested
    await prisma.user.update({
      where: { id: user.id },
      data: {
        totalInvested: {
          increment: investmentAmount,
        },
      },
    });

    res.status(201).json({
      success: true,
      data: {
        investment: {
          id: investment.id,
          indexId: indexRecord.id,
          indexName: indexRecord.name,
          amount: investmentAmount,
          transactionHash: hash,
          investedAt: investment.investedAt,
        },
      },
    });
  }

  /**
   * PUT /api/indexes/:id
   * Update an existing index
   */
  async updateIndex(req: AuthRequest, res: Response): Promise<void> {
    // TODO: Implement with Prisma
    const { index } = req.body;
    const { user } = req;
    if(!user){
      res.status(400).json({ error: { code: 'INVALID_INPUT', message: 'No user provided' } });
      return;
    }
    if(index.creatorId !== user.id){
      res.status(400).json({ error: { code: 'INVALID_INPUT', message: 'You are not the creator of this index' } });
      return;
    }

    const Newindex = await prisma.index.update({
      where: {
        id: index.id,
      },
      data: {
        isPublished: index.isPublic || false,
        totalInvested: index.totalInvested,
      },
    })

    res.status(200).json({ success: true, index: Newindex });
    return;
  }

  /**
   * GET /api/indexes/my/all
   * Get all indexes created by the authenticated user
   */
  async getMyIndexes(req: AuthRequest, res: Response): Promise<void> {
    // TODO: Implement with Prisma
    const { user } = req;
    if(!user){
      res.status(400).json({ error: { code: 'INVALID_INPUT', message: 'No user provided' } });
      return;
    }
    const indexes = await prisma.index.findMany({
      where: {
        creatorId: user.id,
      },
    });
    res.status(200).json({ indexes });
    return;
  }
}
