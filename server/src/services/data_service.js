import { pool } from '../config/database.js';
import { AppError } from '../middlewares/error_handler.js';
import {
  getSettings,
  listApps,
  listCustomSites,
  listEvents,
  listPeriods,
  toSettings,
} from '../models/data_model.js';

/** 客户端时钟超前服务端超过 5 分钟的写入拒绝（防止时钟漂移导致旧数据永远胜出）。 */
const MAX_CLOCK_SKEW_MS = 5 * 60 * 1000;

function parseTimestamp(raw) {
  const time = new Date(raw).getTime();
  if (Number.isNaN(time)) {
    throw new AppError(1001, '时间格式错误', 400);
  }
  return new Date(time);
}

/**
 * 可空时间字段（snoozeUntil/remindedAt/deletedAt）：MySQL DATETIME
 * 不接受 ISO 字符串的 Z 后缀，统一转 Date 或 null；超前值夹紧到服务端时间。
 */
function nullableDate(raw, serverNow) {
  if (raw == null) {
    return null;
  }
  const time = parseTimestamp(raw);
  return time.getTime() - serverNow.getTime() > MAX_CLOCK_SKEW_MS
    ? serverNow
    : time;
}

/**
 * 主时间戳（updatedAt）：超前服务端 5 分钟以上视为时钟漂移，拒绝写入
 * （返回 applied=false），防止被夹紧后"永远最新"覆盖正常数据。
 */
function rejectFutureTimestamp(raw, serverNow) {
  const time = parseTimestamp(raw);
  if (time.getTime() - serverNow.getTime() > MAX_CLOCK_SKEW_MS) {
    throw new AppError(1001, '客户端时间超前过多，请校准系统时钟', 400);
  }
  return time;
}

/** 集合级 LWW：existing 为服务端当前版本的 updatedAt，旧或同刻写入忽略。 */
function isStale(clientUpdatedAt, existingUpdatedAt) {
  if (!existingUpdatedAt) {
    return false;
  }
  return clientUpdatedAt.getTime() <= existingUpdatedAt.getTime();
}

export async function snapshot(userId) {
  const [periods, apps, events, customSites, settings] = await Promise.all([
    listPeriods(userId),
    listApps(userId),
    listEvents(userId),
    listCustomSites(userId),
    getSettings(userId),
  ]);
  return {
    serverTime: new Date().toISOString(),
    periods,
    apps,
    events,
    customSites,
    settings,
  };
}

/**
 * 保存周期套餐（集合级 LWW）。
 * 返回 applied=false 表示客户端版本较旧被忽略。
 */
export async function savePeriods(userId, payload) {
  const connection = await pool.getConnection();
  const serverNow = new Date();
  try {
    await connection.beginTransaction();

    const [existing] = await connection.query(
      'SELECT MAX(`updated_at`) AS latest FROM period_plans WHERE user_id = ?',
      [userId],
    );
    const latest = existing[0]?.latest ?? null;
    const updatedAt = rejectFutureTimestamp(payload.updatedAt, serverNow);
    let applied = true;
    if (isStale(updatedAt, latest)) {
      applied = false;
    } else {
      for (const item of payload.items) {
        await connection.query(
          `INSERT INTO period_plans (user_id, period, carrier, total, used, today, updated_at)
           VALUES (?, ?, ?, ?, ?, ?, ?)
           ON DUPLICATE KEY UPDATE
             carrier = VALUES(carrier), total = VALUES(total), used = VALUES(used),
             today = VALUES(today), updated_at = VALUES(updated_at)`,
          [
            userId,
            item.period,
            item.carrier,
            item.total,
            item.used,
            item.today,
            updatedAt,
          ],
        );
      }
    }
    await connection.commit();
    return { applied, updatedAt: updatedAt.toISOString() };
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
}

/** 保存应用明细（集合级 LWW，整集合覆盖）。 */
export async function saveApps(userId, payload) {
  const connection = await pool.getConnection();
  const serverNow = new Date();
  try {
    await connection.beginTransaction();

    const [existing] = await connection.query(
      'SELECT MAX(`updated_at`) AS latest FROM app_usages WHERE user_id = ?',
      [userId],
    );
    const latest = existing[0]?.latest ?? null;
    const updatedAt = rejectFutureTimestamp(payload.updatedAt, serverNow);
    let applied = true;
    if (isStale(updatedAt, latest)) {
      applied = false;
    } else {
      await connection.query('DELETE FROM app_usages WHERE user_id = ?', [
        userId,
      ]);
      for (let i = 0; i < payload.items.length; i++) {
        const item = payload.items[i];
        await connection.query(
          `INSERT INTO app_usages
             (user_id, period, app_name, gb, color, label, hotspot, sort, updated_at)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
          [
            userId,
            item.period,
            item.appName,
            item.gb,
            item.color,
            item.label,
            item.hotspot ? 1 : 0,
            item.sort ?? i,
            updatedAt,
          ],
        );
      }
    }
    await connection.commit();
    return { applied, updatedAt: updatedAt.toISOString() };
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
}

/** 逐条保存事件（逐条 LWW + 软删除 + client_uuid 幂等）。 */
export async function saveEvents(userId, payload) {
  const connection = await pool.getConnection();
  const serverNow = new Date();
  const results = [];
  try {
    await connection.beginTransaction();
    for (const item of payload.items) {
      const updatedAt = rejectFutureTimestamp(item.updatedAt, serverNow);
      const snoozeUntil = nullableDate(item.snoozeUntil, serverNow);
      const remindedAt = nullableDate(item.remindedAt, serverNow);
      const deletedAt = nullableDate(item.deletedAt, serverNow);
      const createdAt = item.createdAt
        ? parseTimestamp(item.createdAt)
        : updatedAt;
      const [existing] = await connection.query(
        'SELECT `updated_at` FROM events WHERE user_id = ? AND client_uuid = ? LIMIT 1',
        [userId, item.clientUuid],
      );
      const latest = existing[0]?.updated_at ?? null;
      if (isStale(updatedAt, latest)) {
        results.push({ clientUuid: item.clientUuid, applied: false });
        continue;
      }
      await connection.query(
        `INSERT INTO events
           (user_id, client_uuid, title, date, time, done, fired, remind_enabled,
            snooze_until, reminded_at, created_at, updated_at, deleted_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
         ON DUPLICATE KEY UPDATE
           title = VALUES(title), date = VALUES(date), time = VALUES(time),
           done = VALUES(done), fired = VALUES(fired), remind_enabled = VALUES(remind_enabled),
           snooze_until = VALUES(snooze_until), reminded_at = VALUES(reminded_at),
           created_at = VALUES(created_at), updated_at = VALUES(updated_at),
           deleted_at = VALUES(deleted_at)`,
        [
          userId,
          item.clientUuid,
          item.title,
          item.date,
          item.time ?? null,
          item.done ? 1 : 0,
          item.fired ? 1 : 0,
          item.remindEnabled ? 1 : 0,
          snoozeUntil,
          remindedAt,
          createdAt,
          updatedAt,
          deletedAt,
        ],
      );
      results.push({ clientUuid: item.clientUuid, applied: true });
    }
    await connection.commit();
    return { results, serverTime: serverNow.toISOString() };
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
}

/** 保存设置（集合级 LWW，单行 upsert）。 */
export async function saveSettings(userId, payload) {
  const connection = await pool.getConnection();
  const serverNow = new Date();
  try {
    await connection.beginTransaction();
    const [existing] = await connection.query(
      'SELECT `updated_at` FROM user_settings WHERE user_id = ? LIMIT 1',
      [userId],
    );
    const latest = existing[0]?.updated_at ?? null;
    const updatedAt = rejectFutureTimestamp(payload.updatedAt, serverNow);
    let applied = true;
    if (isStale(updatedAt, latest)) {
      applied = false;
    } else {
      await connection.query(
        `INSERT INTO user_settings (user_id, interval_sec, data_warn, batt_warn, updated_at)
         VALUES (?, ?, ?, ?, ?)
         ON DUPLICATE KEY UPDATE
           interval_sec = VALUES(interval_sec), data_warn = VALUES(data_warn),
           batt_warn = VALUES(batt_warn), updated_at = VALUES(updated_at)`,
        [userId, payload.intervalSec, payload.dataWarn, payload.battWarn, updatedAt],
      );
    }
    await connection.commit();
    return { applied, updatedAt: updatedAt.toISOString() };
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
}

/** 新增自定义入口（client_uuid 幂等；重复时按 LWW 决定是否覆盖）。 */
export async function createCustomSite(userId, payload) {
  const connection = await pool.getConnection();
  const serverNow = new Date();
  try {
    await connection.beginTransaction();
    const updatedAt = rejectFutureTimestamp(payload.updatedAt, serverNow);
    const [existing] = await connection.query(
      'SELECT `id`, `updated_at` FROM custom_sites WHERE user_id = ? AND client_uuid = ? LIMIT 1',
      [userId, payload.clientUuid],
    );
    let id;
    if (existing[0]) {
      id = existing[0].id;
      if (isStale(updatedAt, existing[0].updated_at)) {
        await connection.commit();
        return { id, applied: false };
      }
      await connection.query(
        `UPDATE custom_sites SET name = ?, url = ?, sort = ?, updated_at = ?, deleted_at = NULL
         WHERE id = ? AND user_id = ?`,
        [payload.name, payload.url, payload.sort ?? 0, updatedAt, id, userId],
      );
    } else {
      const [result] = await connection.query(
        `INSERT INTO custom_sites (user_id, client_uuid, name, url, sort, updated_at)
         VALUES (?, ?, ?, ?, ?, ?)`,
        [userId, payload.clientUuid, payload.name, payload.url, payload.sort ?? 0, updatedAt],
      );
      id = Number(result.insertId);
    }
    await connection.commit();
    return { id, applied: true };
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
}

/** 删除自定义入口（软删除；:idOrUuid 可为服务端自增 ID 或 client_uuid）。 */
export async function deleteCustomSite(userId, idOrUuid) {
  const connection = await pool.getConnection();
  const serverNow = new Date();
  try {
    await connection.beginTransaction();
    const numericId = Number(idOrUuid);
    const where = Number.isInteger(numericId) && numericId > 0
      ? '`id` = ?'
      : '`client_uuid` = ?';
    const value = Number.isInteger(numericId) && numericId > 0
      ? numericId
      : String(idOrUuid);
    const [result] = await connection.query(
      `UPDATE custom_sites
       SET deleted_at = ?, updated_at = ?
       WHERE user_id = ? AND ${where} AND deleted_at IS NULL`,
      [serverNow, serverNow, userId, value],
    );
    await connection.commit();
    if (result.affectedRows === 0) {
      throw new AppError(2001, '入口不存在', 404);
    }
    return { deleted: true };
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
}

export { toSettings };
