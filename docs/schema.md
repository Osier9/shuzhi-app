# 资源哨兵 · 数据库表结构（v1.1）

> 服务端：MySQL 8.x；客户端：sqflite。
> 时间统一 UTC 存储，展示按设备本地时区。

## 1. 服务端表

### 1.1 users

| 字段 | 类型 | 说明 |
|---|---|---|
| id | BIGINT UNSIGNED PK | 主键 |
| username | VARCHAR(50) UNIQUE | 用户名 |
| password_hash | VARCHAR(255) | bcrypt 哈希 |
| created_at | DATETIME(3) | 创建时间 |
| updated_at | DATETIME(3) | 更新时间 |

### 1.2 period_plans

| 字段 | 类型 | 说明 |
|---|---|---|
| id | BIGINT UNSIGNED PK | 主键 |
| user_id | BIGINT UNSIGNED FK | 用户，级联删除 |
| period | ENUM('day','week','month') | 周期 |
| carrier | VARCHAR(20) | 运营商 |
| total | DECIMAL(10,2) | 周期总量 GB |
| used | DECIMAL(10,2) | 周期已用 GB |
| today | DECIMAL(10,2) | 周期内最近一天用量 GB |
| updated_at | DATETIME(3) | LWW 时间 |

唯一键：`(user_id, period)`。

### 1.3 app_usages

| 字段 | 类型 | 说明 |
|---|---|---|
| id | BIGINT UNSIGNED PK | 主键 |
| user_id | BIGINT UNSIGNED FK | 用户 |
| period | ENUM('day','week','month') | 周期 |
| app_name | VARCHAR(50) | 应用名 |
| gb | DECIMAL(10,2) | 用量 GB |
| color | VARCHAR(10) | 图标色 |
| label | VARCHAR(4) | 图标字 |
| hotspot | TINYINT(1) | 是否热点 |
| sort | INT | 排序 |
| updated_at | DATETIME(3) | LWW 时间 |

索引：`(user_id, period)`。

### 1.4 events

| 字段 | 类型 | 说明 |
|---|---|---|
| id | BIGINT UNSIGNED PK | 主键 |
| user_id | BIGINT UNSIGNED FK | 用户 |
| title | VARCHAR(200) | 事件内容 |
| date | DATE | 提醒日期 |
| time | TIME NULL | 提醒时间，可空 |
| done | TINYINT(1) | 是否完成 |
| fired | TINYINT(1) | 是否已提醒 |
| remind_enabled | TINYINT(1) | 是否开启到点提醒 |
| snooze_until | DATETIME(3) NULL | 稍后提醒到期时间 |
| reminded_at | DATETIME(3) NULL | 最近提醒时间 |
| client_uuid | CHAR(36) | 客户端幂等键 |
| created_at | DATETIME(3) | 创建时间 |
| updated_at | DATETIME(3) | LWW 时间 |
| deleted_at | DATETIME(3) NULL | 软删除 |

唯一键：`(user_id, client_uuid)`；索引：`(user_id, date)`。

### 1.5 custom_sites

| 字段 | 类型 | 说明 |
|---|---|---|
| id | BIGINT UNSIGNED PK | 主键 |
| user_id | BIGINT UNSIGNED FK | 用户 |
| name | VARCHAR(20) | 名称（界面限制 1–6 字） |
| url | VARCHAR(500) | 网址 |
| sort | INT | 排序 |
| client_uuid | CHAR(36) | 客户端幂等键 |
| updated_at | DATETIME(3) | LWW 时间 |
| deleted_at | DATETIME(3) NULL | 软删除 |

唯一键：`(user_id, client_uuid)`；索引：`(user_id, sort)`。

### 1.6 user_settings

| 字段 | 类型 | 说明 |
|---|---|---|
| user_id | BIGINT UNSIGNED PK/FK | 用户 |
| interval_sec | INT | 刷新间隔，2–60 |
| data_warn | INT | 流量告警阈值，1–100 |
| batt_warn | INT | 电量告警阈值，1–100 |
| updated_at | DATETIME(3) | LWW 时间 |

> 趋势数据不建服务端表：电量本机采样、流量由 `NetworkStatsManager` 本机统计，均只存客户端本地。

## 2. 客户端本地表（sqflite，S4 已实现）

库文件：`resource_sentinel.db`，版本 `1`（`app/lib/data/local/app_database.dart`）。

| 表 | 用途 | 关键字段 |
|---|---|---|
| period_plans | 日/周/月套餐 | period(PK), carrier, total, used, today, demo, updated_at, dirty |
| app_usages | 应用明细 | id, period, app_name, gb, color, label, hotspot, sort, demo, updated_at, dirty |
| events | 事件待办 | client_uuid(PK), title, date, time, done, fired, remind_enabled, snooze_until, reminded_at, created_at, updated_at, deleted_at, dirty |
| custom_sites | 自定义入口 | client_uuid(PK), name, url, sort, updated_at, deleted_at, dirty |
| settings | 设置与界面状态 | id=1, interval_sec, data_warn, batt_warn, last_page, overview_range, overview_from, overview_to, detail_range, detail_from, detail_to, updated_at, dirty |
| trend_points | 流量/电量趋势桶 | id, period, bucket, traffic_mb, battery_percent, recorded_at |
| battery_samples | 电量采样 | id, level, charging, sampled_at |
| sync_meta | 同步元数据 | key(PK), value（如 last_sync_at） |

同步字段约定：

- `dirty=1` 表示本地有未推送修改。
- `deleted_at` 非空表示软删除，待同步。
- 离线新建使用客户端 UUID；首次同步后回填服务端 ID。

演示数据约定：

- 首次启动写入三套套餐与三套应用明细，`demo=1`、`dirty=0`。
- 界面显示“示例”标记；演示套餐不参与告警，S9 首次同步不上传。
- 用户保存套餐后该周期 `demo=0`、`dirty=1`。

界面状态约定：

- `last_page`、`overview_range/from/to`、`detail_range/from/to` 为设备本地状态，
  只更新对应列，不改动 `updated_at/dirty`，不参与云同步。

## 3. 迁移

```bash
cd server
cp .env.example .env   # 配置 DB_*
npm run migrate
```

迁移文件按文件名排序执行，记录在 `schema_migrations` 表；所有建表语句使用 `IF NOT EXISTS`，可安全重跑。

> MySQL 8.0 已安装并在 `server/.env` 配置，S2 阶段迁移执行成功。
