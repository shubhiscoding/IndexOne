import { Response } from 'express';
import { AuthRequest } from '../middleware/auth.middleware';

export class InvestmentController {
  /**
   * POST /api/investments
   * Create a new investment (execute trades via DFlow)
   */
  async createInvestment(req: AuthRequest, res: Response): Promise<void> {
    // TODO: Implement with Prisma + DFlow + Jupiter
    const { user } = req;
    const { index } = req.body; 
    console.log(index);
    console.log(user);
    res.status(501).json({ error: { code: 'NOT_IMPLEMENTED', message: 'createInvestment not implemented yet' } });
    return;
  }

  /**
   * GET /api/investments/user
   * Get all investments for the authenticated user
   */
  async getUserInvestments(_req: AuthRequest, res: Response): Promise<void> {
    // TODO: Implement with Prisma
    res.status(501).json({ error: { code: 'NOT_IMPLEMENTED', message: 'getUserInvestments not implemented yet' } });
    return;
  }

  /**
   * GET /api/investments/:id
   * Get detailed information about a specific investment
   */
  async getInvestmentDetail(_req: AuthRequest, res: Response): Promise<void> {
    // TODO: Implement with Prisma
    res.status(501).json({ error: { code: 'NOT_IMPLEMENTED', message: 'getInvestmentDetail not implemented yet' } });
    return;
  }
}
