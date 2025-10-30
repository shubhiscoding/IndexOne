import express, { Application } from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import authRoutes from './routes/auth.routes';
import indexRoutes from './routes/index.routes';
import investmentRoutes from './routes/investment.routes';
import dashboardRoutes from './routes/dashboard.routes';
import tokenRoutes from './routes/token.routes';
import userRoutes from './routes/user.routes';
import rpcRoutes from './routes/rpc.routes';
import { errorHandler } from './middleware/error.middleware';
import { requestLogger } from './middleware/logger.middleware';

dotenv.config();

const app: Application = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors({
  origin: process.env.ALLOWED_ORIGINS?.split(',') || '*',
  credentials: true
}));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(requestLogger);

// Health check
app.get('/health', (_req, res) => {
  res.json({ 
    status: 'ok', 
    timestamp: new Date().toISOString(),
    service: 'IndexOne API'
  });
});

// API Routes
app.use('/api/auth', authRoutes);
app.use('/api/indexes', indexRoutes);
app.use('/api/investments', investmentRoutes);
app.use('/api/dashboard', dashboardRoutes);
app.use('/api/tokens', tokenRoutes);
app.use('/api/user', userRoutes);
app.use('/api/rpc', rpcRoutes);

// Error handling
app.use(errorHandler);

// Start server
app.listen(PORT, () => {
  console.log(`🚀 IndexOne API running on port ${PORT}`);
  console.log(`📝 Environment: ${process.env.NODE_ENV}`);
  console.log(`🔗 Health check: http://localhost:${PORT}/health`);
});

export default app;
