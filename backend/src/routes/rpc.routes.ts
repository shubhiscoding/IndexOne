import { Router } from 'express';
import { RpcController } from '../controllers/rpc.controller';

const router = Router();
const rpcController = new RpcController();

// Solana RPC proxy endpoint
router.post('/solana', rpcController.proxySolanaRpc);

export default router;
