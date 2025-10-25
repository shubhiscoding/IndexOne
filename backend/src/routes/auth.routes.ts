import { Router } from 'express';
import { AuthController } from '../controllers/auth.controller';
import { authenticatePrivy } from '../middleware/auth.middleware';

const router = Router();
const authController = new AuthController();

/**
 * POST /api/auth/privy-login
 * Handle Privy authentication and create/update user in database
 */
router.post('/privy-login', authController.privyLogin);

/**
 * POST /api/auth/logout
 * Logout user (optional - mainly for cleanup)
 */
router.post('/logout', authenticatePrivy, authController.logout);

/**
 * GET /api/auth/verify
 * Verify current authentication token
 */
router.get('/verify', authenticatePrivy, authController.verify);

export default router;
