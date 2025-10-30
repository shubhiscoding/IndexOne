import { Request, Response } from 'express';

export class RpcController {
  /**
   * POST /api/rpc/solana
   * Proxy Solana RPC requests to Helius
   */
  async proxySolanaRpc(req: Request, res: Response): Promise<void> {
    try {
      const rpcUrl = process.env.HELIUS_RPC;
      
      if (!rpcUrl) {
        res.status(500).json({ 
          error: { 
            code: 'SERVER_ERROR', 
            message: 'RPC URL not configured' 
          } 
        });
        return;
      }

      // Forward the request to Helius
      const response = await fetch(rpcUrl, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(req.body),
      });

      const data = await response.json();
      res.status(response.status).json(data);
      return;
    } catch (error) {
      console.error('RPC proxy error:', error);
      res.status(500).json({ 
        error: { 
          code: 'SERVER_ERROR', 
          message: 'Failed to proxy RPC request' 
        } 
      });
      return;
    }
  }
}
