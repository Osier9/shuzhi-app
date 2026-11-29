import { Router } from 'express';

import { ok } from '../utils/response.js';
import { authRouter } from './auth.js';

export const apiRouter = Router();

apiRouter.get('/', (req, res) =>
  ok(res, {
    name: 'resource-sentinel-api',
    version: '0.2.0',
  }),
);

apiRouter.use('/auth', authRouter);
