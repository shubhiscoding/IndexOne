import { Router } from 'express';
import { InvestmentController } from '../controllers/investment.controller';
import { authenticatePrivy } from '../middleware/auth.middleware';

const router = Router();
const investmentController = new InvestmentController();

// All investment routes require authentication
router.post('/', authenticatePrivy, investmentController.createInvestment);
router.get('/user', authenticatePrivy, investmentController.getUserInvestments);
router.get('/:id', authenticatePrivy, investmentController.getInvestmentDetail);

export default router;
