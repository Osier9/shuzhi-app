import { Router } from 'express';
import { ipKeyGenerator, rateLimit } from 'express-rate-limit';

import * as authController from '../controllers/auth_controller.js';
import { requireAuth } from '../middlewares/auth.js';
import { fail } from '../utils/response.js';

const LOGIN_WINDOW_MS = 60_000;
const LOGIN_MAX_FAILURES = 5;

const loginLimiter = rateLimit({
  windowMs: LOGIN_WINDOW_MS,
  limit: LOGIN_MAX_FAILURES,
  standardHeaders: true,
  legacyHeaders: false,
  skipSuccessfulRequests: true,
  keyGenerator: (req) => {
    const username = String(req.body?.username ?? '').trim().toLowerCase();
    return `${ipKeyGenerator(req.ip ?? '')}:${username}`;
  },
  handler: (req, res) => fail(res, 429, 1006, '请求过于频繁，请稍后再试'),
});

export const authRouter = Router();

authRouter.post('/register', authController.register);
authRouter.post('/login', loginLimiter, authController.login);
authRouter.get('/me', requireAuth, authController.me);
authRouter.delete('/me', requireAuth, authController.deleteMe);
