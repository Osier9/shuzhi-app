import { pool } from '../config/database.js';

const PERIOD_COLUMNS =
  '`period`, `carrier`, `total`, `used`, `today`, `updated_at`';

const APP_COLUMNS =
  '`period`, `app_name`, `gb`, `color`, `label`, `hotspot`, `sort`, `updated_at`';

const EVENT_COLUMNS =
  '`client_uuid`, `title`, `date`, `time`, `done`, `fired`, `remind_enabled`, ' +
  '`snooze_until`, `reminded_at`, `created_at`, `updated_at`, `deleted_at`';

const SITE_COLUMNS =
  '`id`, `client_uuid`, `name`, `url`, `sort`, `updated_at`, `deleted_at`';

const SETTINGS_COLUMNS =
  '`interval_sec`, `data_warn`, `batt_warn`, `updated_at`';

function iso(value) {
  return value instanceof Date ? value.toISOString() : value ?? null;
}

function toPeriod(row) {
  return {
    period: row.period,
    carrier: row.carrier,
    total: Number(row.total),
    used: Number(row.used),
    today: Number(row.today),
    updatedAt: iso(row.updated_at),
  };
}

function toApp(row) {
  return {
    period: row.period,
    appName: row.app_name,
    gb: Number(row.gb),
    color: row.color,
    label: row.label,
    hotspot: row.hotspot === 1,
    sort: row.sort,
    updatedAt: iso(row.updated_at),
  };
}

function toEvent(row) {
  return {
    clientUuid: row.client_uuid,
    title: row.title,
    date: typeof row.date === 'string' ? row.date : iso(row.date)?.slice(0, 10),
    time:
      typeof row.time === 'string'
        ? row.time.slice(0, 5)
        : row.time == null
          ? null
          : iso(row.time)?.slice(11, 16),
    done: row.done === 1,
    fired: row.fired === 1,
    remindEnabled: row.remind_enabled === 1,
    snoozeUntil: iso(row.snooze_until),
    remindedAt: iso(row.reminded_at),
    createdAt: iso(row.created_at),
    updatedAt: iso(row.updated_at),
    deletedAt: iso(row.deleted_at),
  };
}

function toSite(row) {
  return {
    id: Number(row.id),
    clientUuid: row.client_uuid,
    name: row.name,
    url: row.url,
    sort: row.sort,
    updatedAt: iso(row.updated_at),
    deletedAt: iso(row.deleted_at),
  };
}

function toSettings(row) {
  if (!row) {
    return null;
  }
  return {
    intervalSec: row.interval_sec,
    dataWarn: row.data_warn,
    battWarn: row.batt_warn,
    updatedAt: iso(row.updated_at),
  };
}

export async function listPeriods(userId) {
  const [rows] = await pool.query(
    `SELECT ${PERIOD_COLUMNS} FROM period_plans WHERE user_id = ? ORDER BY period`,
    [userId],
  );
  return rows.map(toPeriod);
}

export async function listApps(userId) {
  const [rows] = await pool.query(
    `SELECT ${APP_COLUMNS} FROM app_usages WHERE user_id = ? ORDER BY period, sort`,
    [userId],
  );
  return rows.map(toApp);
}

export async function listEvents(userId) {
  const [rows] = await pool.query(
    `SELECT ${EVENT_COLUMNS} FROM events WHERE user_id = ? AND deleted_at IS NULL ORDER BY date, time`,
    [userId],
  );
  return rows.map(toEvent);
}

export async function listCustomSites(userId) {
  const [rows] = await pool.query(
    `SELECT ${SITE_COLUMNS} FROM custom_sites WHERE user_id = ? AND deleted_at IS NULL ORDER BY sort, updated_at`,
    [userId],
  );
  return rows.map(toSite);
}

export async function getSettings(userId) {
  const [rows] = await pool.query(
    `SELECT ${SETTINGS_COLUMNS} FROM user_settings WHERE user_id = ? LIMIT 1`,
    [userId],
  );
  return toSettings(rows[0]);
}

export { toPeriod, toApp, toEvent, toSite, toSettings };
