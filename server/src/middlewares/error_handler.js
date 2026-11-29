import { ZodError } from 'zod';

import { logger } from '../utils/logger.js';
import { fail } from '../utils/response.js';

export class AppError extends Error {
  constructor(code, message, status = 400, cause) {
    super(message, { cause });
    this.name = 'AppError';
    this.code = code;
    this.status = status;
  }
}

export function notFound(req, res) {
  return fail(res, 404, 2001, '资源不存在');
}

export function errorHandler(error, req, res, next) {
  if (res.headersSent) {
    return next(error);
  }
  if (error instanceof ZodError) {
    return fail(res, 400, 1001, '参数错误', error.issues);
  }
  if (error instanceof AppError) {
    return fail(res, error.status, error.code, error.message);
  }
  logger.error(
    { err: error, method: req.method, url: req.originalUrl },
    'unhandled error',
  );
  return fail(res, 500, 5000, '服务器错误');
}
