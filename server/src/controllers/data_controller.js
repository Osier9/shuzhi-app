import { z } from 'zod';

import * as dataService from '../services/data_service.js';
import { ok } from '../utils/response.js';

const isoTimestamp = z
  .string({ error: 'updatedAt 不能为空' })
  .refine((value) => !Number.isNaN(new Date(value).getTime()), '时间格式错误');

const periodItemSchema = z.object({
  period: z.enum(['day', 'week', 'month']),
  carrier: z.string().trim().min(1).max(20),
  total: z.number().min(0).max(1_000_000),
  used: z.number().min(0).max(1_000_000),
  today: z.number().min(0).max(1_000_000),
});

const periodsSchema = z.object({
  updatedAt: isoTimestamp,
  items: z.array(periodItemSchema).max(10),
});

const appItemSchema = z.object({
  period: z.enum(['day', 'week', 'month']),
  appName: z.string().trim().min(1).max(50),
  gb: z.number().min(0).max(1_000_000),
  color: z.string().regex(/^#[0-9a-fA-F]{6}$/, '颜色格式错误'),
  label: z.string().max(4),
  hotspot: z.boolean().default(false),
  sort: z.number().int().min(0).optional(),
});

const appsSchema = z.object({
  updatedAt: isoTimestamp,
  items: z.array(appItemSchema).max(200),
});

const eventItemSchema = z.object({
  clientUuid: z.string().uuid('clientUuid 格式错误'),
  title: z.string().trim().min(1).max(200),
  date: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, '日期格式错误'),
  time: z
    .string()
    .regex(/^([01]\d|2[0-3]):[0-5]\d$/, '时间格式错误')
    .optional()
    .nullable(),
  done: z.boolean().default(false),
  fired: z.boolean().default(false),
  remindEnabled: z.boolean().default(true),
  snoozeUntil: isoTimestamp.nullable().optional(),
  remindedAt: isoTimestamp.nullable().optional(),
  createdAt: isoTimestamp.optional(),
  updatedAt: isoTimestamp,
  deletedAt: isoTimestamp.nullable().optional(),
});

const eventsSchema = z.object({
  items: z.array(eventItemSchema).max(500),
});

const settingsSchema = z.object({
  updatedAt: isoTimestamp,
  intervalSec: z.number().int().min(2).max(60),
  dataWarn: z.number().int().min(1).max(100),
  battWarn: z.number().int().min(1).max(100),
});

const customSiteSchema = z.object({
  clientUuid: z.string().uuid('clientUuid 格式错误'),
  name: z.string().trim().min(1, '名称不能为空').max(6, '名称最多 6 字'),
  url: z
    .string()
    .trim()
    .max(500)
    .refine((value) => /^https?:\/\/.+/i.test(value), 'URL 必须为 http/https'),
  sort: z.number().int().min(0).optional(),
  updatedAt: isoTimestamp,
});

export async function snapshot(req, res) {
  const data = await dataService.snapshot(req.auth.userId);
  return ok(res, data);
}

export async function savePeriods(req, res) {
  const payload = periodsSchema.parse(req.body);
  const result = await dataService.savePeriods(req.auth.userId, payload);
  return ok(res, result);
}

export async function saveApps(req, res) {
  const payload = appsSchema.parse(req.body);
  const result = await dataService.saveApps(req.auth.userId, payload);
  return ok(res, result);
}

export async function saveEvents(req, res) {
  const payload = eventsSchema.parse(req.body);
  const result = await dataService.saveEvents(req.auth.userId, payload);
  return ok(res, result);
}

export async function saveSettings(req, res) {
  const payload = settingsSchema.parse(req.body);
  const result = await dataService.saveSettings(req.auth.userId, payload);
  return ok(res, result);
}

export async function createCustomSite(req, res) {
  const payload = customSiteSchema.parse(req.body);
  const result = await dataService.createCustomSite(req.auth.userId, payload);
  return ok(res, result);
}

export async function deleteCustomSite(req, res) {
  const result = await dataService.deleteCustomSite(
    req.auth.userId,
    req.params.idOrUuid,
  );
  return ok(res, result);
}
