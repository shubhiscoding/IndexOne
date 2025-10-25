import { Response } from 'express';
import { AuthRequest } from '../middleware/auth.middleware';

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
}
