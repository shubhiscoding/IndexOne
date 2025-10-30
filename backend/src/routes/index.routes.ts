import { Router } from 'express';
import { IndexController } from '../controllers/index.controller';
import { authenticatePrivy, optionalAuth } from '../middleware/auth.middleware';

const router = Router();
const indexController = new IndexController();

// Public routes (with optional auth)
router.get('/', optionalAuth, indexController.getIndexes);
router.get('/:id', optionalAuth, indexController.getIndexDetail);

// Protected routes (require authentication)
router.post('/prepare', authenticatePrivy, indexController.prepareIndexTransaction);
router.post('/save', authenticatePrivy, indexController.saveIndexAfterTransaction);
router.put('/:id', authenticatePrivy, indexController.updateIndex);
router.get('/my/all', authenticatePrivy, indexController.getMyIndexes);

export default router;
