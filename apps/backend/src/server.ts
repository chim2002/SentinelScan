import app from './app.js';
import { env } from './config/env.js';
import { logger } from './config/logger.js';
import { prisma } from './config/database.js';

const startServer = async (): Promise<void> => {
  try {
    // Connect to PostgreSQL before accepting requests
    await prisma.$connect();

    logger.info('Database connection established');

    const server = app.listen(env.PORT, () => {
      logger.info(
        {
          port: env.PORT,
          environment: env.NODE_ENV,
        },
        'SentinelScan API started successfully',
      );
    });

    // Gracefully shut down the application
    const shutdown = (signal: string): void => {
      logger.info({ signal }, 'Shutdown signal received');

      server.close(async (error) => {
        if (error) {
          logger.error({ error }, 'Error closing HTTP server');
          process.exitCode = 1;
        }

        try {
          await prisma.$disconnect();
          logger.info('Database connection closed');
        } catch (disconnectError) {
          logger.error({ error: disconnectError }, 'Error disconnecting from database');
          process.exitCode = 1;
        }
      });
    };

    process.once('SIGINT', () => shutdown('SIGINT'));
    process.once('SIGTERM', () => shutdown('SIGTERM'));
  } catch (error) {
    logger.error({ error }, 'Failed to start SentinelScan API');

    await prisma.$disconnect();
    process.exitCode = 1;
  }
};

void startServer();
