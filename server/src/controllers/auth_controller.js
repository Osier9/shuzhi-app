import { z } from 'zod';

import { env } from '../config/env.js';
import * as authService from '../services/auth_service.js';
import { ok } from '../utils/response.js';

const usernameSchema = z
  .string({ error: '用户名不能为空' })
  .trim()
  .min(3, '用户名至少 3 位')
  .max(20, '用户名最多 20 位')
  .regex(/^[\p{Script=Han}A-Za-z0-9_]+$/u, '用户名只能包含中文、字母、数字和下划线');

const passwordSchema = z
  .string({ error: '密码不能为空' })
  .min(6, '密码至少 6 位')
  .max(64, '密码最多 64 位')
  .refine((value) => Buffer.byteLength(value, 'utf8') <= 72, '密码过长');

const credentialsSchema = z.object({
  username: usernameSchema,
  password: passwordSchema,
});

const deleteAccountSchema = z.object({
  password: z.string({ error: '请输入密码' }).min(1, '请输入密码'),
});

export async function register(req, res) {
  const { username, password } = credentialsSchema.parse(req.body);
  const user = await authService.register(username, password);
  return ok(res, user, '注册成功');
}

export async function login(req, res) {
  const { username, password } = credentialsSchema.parse(req.body);
  const { token, user } = await authService.login(username, password);
  return ok(res, {
    token,
    expiresIn: env.jwt.expiresIn,
    user,
  });
}

export async function me(req, res) {
  const user = await authService.getCurrentUser(req.auth.userId);
  return ok(res, user);
}

export async function deleteMe(req, res) {
  const { password } = deleteAccountSchema.parse(req.body);
  await authService.removeAccount(req.auth.userId, password);
  return ok(res, null, '账号已注销');
}
