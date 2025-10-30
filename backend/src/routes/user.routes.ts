import { Router } from 'express';
import { UserController } from '../controllers/user.controller';
import { authenticatePrivy } from '../middleware/auth.middleware';

const router = Router();
const userController = new UserController();

// All user routes require authentication
router.get('/me', authenticatePrivy, userController.getCurrentUser);
router.put('/me', authenticatePrivy, userController.updateUser);
router.get('/portfolio', authenticatePrivy, userController.getPortfolio);
router.get('/usdc', authenticatePrivy, userController.getUSDCBalance);
router.get('/sol-gas', authenticatePrivy, userController.getSolGasBalance);
router.get('/investments', authenticatePrivy, userController.getInvestments);
router.get('/private-key', authenticatePrivy, userController.getPrivateKey);

export default router;
