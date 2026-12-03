import { pool } from '../config/database.js';
import { AppError } from './error_handler.js';
import { verifyToken } from '../utils/jwt.js';

function unauthorized() {
  return new AppError(1002, '未登录或登录已失效', 401);
}

export async function requireAuth(req, res, next) {
  const header = req.headers.authorization ?? '';
  const [scheme, token] = header.split(' ');

  if (scheme !== 'Bearer' || !token) {
    return next(unauthorized());
  }

  let userId;
  let username;
  try {
    const payload = verifyToken(token);
    userId = Number(payload.sub);
    username = payload.username;
    if (!Number.isInteger(userId) || userId <= 0) {
      return next(unauthorized());
    }
  } catch {
    return next(unauthorized());
  }

  // 注销账号后令牌必须失效：JWT 签名仍有效但用户已删除。
  try {
    const [rows] = await pool.query(
      'SELECT 1 FROM users WHERE id = ? LIMIT 1',
      [userId],
    );
    if (rows.length === 0) {
      return next(unauthorized());
    }
  } catch (error) {
    return next(error);
  }

  req.auth = { userId, username };
  return next();
}
