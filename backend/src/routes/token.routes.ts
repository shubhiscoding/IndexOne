import { Router } from 'express';
import { TokenController } from '../controllers/token.controller';

const router = Router();
const tokenController = new TokenController();

// Public routes - now using Jupiter API
router.get('/search', tokenController.searchTokens);
router.get('/popular', tokenController.getPopularTokens);
router.get('/:mintAddress', tokenController.getTokenDetail);

export default router;
