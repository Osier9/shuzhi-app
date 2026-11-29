import { AppError } from './error_handler.js';
import { verifyToken } from '../utils/jwt.js';

function unauthorized() {
  return new AppError(1002, '未登录或登录已失效', 401);
}

export function requireAuth(req, res, next) {
  const header = req.headers.authorization ?? '';
  const [scheme, token] = header.split(' ');

  if (scheme !== 'Bearer' || !token) {
    return next(unauthorized());
  }

  try {
    const payload = verifyToken(token);
    const userId = Number(payload.sub);
    if (!Number.isInteger(userId) || userId <= 0) {
      return next(unauthorized());
    }
    req.auth = { userId, username: payload.username };
    return next();
  } catch {
    return next(unauthorized());
  }
}
