import { Router } from 'express';

import { ok } from '../utils/response.js';
import { authRouter } from './auth.js';
import { dataRouter } from './data.js';

export const apiRouter = Router();

apiRouter.get('/', (req, res) =>
  ok(res, {
    name: 'resource-sentinel-api',
    version: '0.3.0',
  }),
);

apiRouter.use('/auth', authRouter);
apiRouter.use('/data', dataRouter);
