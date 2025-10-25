import { Router } from 'express';
import { UserController } from '../controllers/user.controller';
import { authenticatePrivy } from '../middleware/auth.middleware';

const router = Router();
const userController = new UserController();

// All user routes require authentication
router.get('/me', authenticatePrivy, userController.getCurrentUser);
router.put('/me', authenticatePrivy, userController.updateUser);

export default router;
