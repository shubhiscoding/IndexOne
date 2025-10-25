import { Router } from 'express';
import { DashboardController } from '../controllers/dashboard.controller';
import { authenticatePrivy } from '../middleware/auth.middleware';

const router = Router();
const dashboardController = new DashboardController();

// All dashboard routes require authentication
router.get('/creator', authenticatePrivy, dashboardController.getCreatorStats);
router.get('/portfolio', authenticatePrivy, dashboardController.getPortfolio);

export default router;
