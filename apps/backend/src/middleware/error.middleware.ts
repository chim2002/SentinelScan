import type { ErrorRequestHandler, RequestHandler } from 'express';
import { logger } from '../config/logger.js';
import { sendError } from '../utils/api-response.js';

export class ApiError extends Error {
  constructor(
    public statusCode: number,
    public code: string,
    message: string,
  ) {
    super(message);
    this.name = 'ApiError';
  }
}

// Handles requests that don't match any route
export const notFoundHandler: RequestHandler = (_req, res) => {
  res.status(404).json({
    success: false,
    error: {
      code: 'NOT_FOUND',
      message: 'The requested resource was not found',
    },
  });
};

// Handles errors from the application
export const errorHandler: ErrorRequestHandler = (err, _req, res, _next) => {
  if (err instanceof ApiError) {
    return sendError(res, err.statusCode, err.code, err.message);
  }

  // Do not expose internal error details to API users
  logger.error({ err }, 'Unhandled application error');

  return sendError(res, 500, 'INTERNAL_SERVER_ERROR', 'An unexpected error occurred');
};
