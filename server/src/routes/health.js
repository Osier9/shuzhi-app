import { Router } from 'express';

import { checkDatabase } from '../config/database.js';
import { ok } from '../utils/response.js';

export const healthRouter = Router();

healthRouter.get('/health', async (req, res) => {
  let database = 'down';
  try {
    await checkDatabase();
    database = 'up';
  } catch {
    database = 'down';
  }
  return ok(res, {
    status: 'ok',
    database,
    time: new Date().toISOString(),
  });
});
