import bcrypt from 'bcrypt';

import { AppError } from '../middlewares/error_handler.js';
import {
  createUser,
  deleteUser,
  findById,
  findByUsername,
} from '../models/user_model.js';
import { signToken } from '../utils/jwt.js';

const BCRYPT_ROUNDS = 12;

/** 用户不存在时也执行一次比对，避免通过响应时间枚举用户名。 */
const DUMMY_HASH =
  '$2b$12$dhmUcy6Pf5x3EnuUbFXDQOEI5sBX5EFZwEFqmXbW6jBJdL/tMNufu';

function publicUser(user) {
  return { id: user.id, username: user.username };
}

export async function register(username, password) {
  const existing = await findByUsername(username);
  if (existing) {
    throw new AppError(1004, '用户名已存在', 409);
  }

  const passwordHash = await bcrypt.hash(password, BCRYPT_ROUNDS);
  try {
    return await createUser(username, passwordHash);
  } catch (error) {
    if (error?.code === 'ER_DUP_ENTRY') {
      throw new AppError(1004, '用户名已存在', 409);
    }
    throw error;
  }
}

export async function login(username, password) {
  const user = await findByUsername(username);
  const hash = user?.passwordHash ?? DUMMY_HASH;
  const matched = await bcrypt.compare(password, hash);
  if (!user || !matched) {
    throw new AppError(1005, '用户名或密码错误', 401);
  }

  return {
    token: signToken(user),
    user: publicUser(user),
  };
}

export async function getCurrentUser(userId) {
  const user = await findById(userId);
  if (!user) {
    throw new AppError(1002, '未登录或登录已失效', 401);
  }
  return publicUser(user);
}

export async function removeAccount(userId, password) {
  const user = await findById(userId);
  if (!user) {
    throw new AppError(1002, '未登录或登录已失效', 401);
  }

  const matched = await bcrypt.compare(password, user.passwordHash);
  if (!matched) {
    throw new AppError(1005, '密码错误', 401);
  }

  await deleteUser(userId);
}
