import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import healthRoutes from './routes/health.routes.js';
import { errorHandler, notFoundHandler } from './middleware/error.middleware.js';
import { pinoHttp } from 'pino-http';
import { logger } from './config/logger.js';
import { env } from './config/env.js';
import projectRoutes from './routes/project.routes.js';

const app = express();

// HTTP request logging
app.use(pinoHttp({ logger }));

// Security-related HTTP headers
app.use(helmet());

// Allow frontend requests (we'll restrict origins later)
app.use(
  cors({
    origin: env.FRONTEND_ORIGIN,
  }),
);

// Parse incoming JSON request bodies
app.use(express.json({ limit: '1mb' }));

// Parse incoming URL-encoded request bodies
app.use(express.urlencoded({ extended: true, limit: '1mb' }));

// Health check endpoint
app.use('/api/v1/health', healthRoutes);
app.use('/api/v1/projects', projectRoutes);

// Basic root endpoint
app.get('/', (_req, res) => {
  res.json({
    message: 'Welcome to SentinelScan API',
  });
});

// Handle unknown routes
app.use(notFoundHandler);

// Centralized error handling (must be last)
app.use(errorHandler);

export default app;
