# 资源哨兵 · 接口文档（v1.1 契约）

> 状态：S1 冻结契约；S2 实现鉴权接口，S9 实现数据接口。
> Base URL：`/api`；除注册/登录外均需 `Authorization: Bearer <jwt>`。

## 1. 通用约定

### 1.1 请求/响应

- `Content-Type: application/json; charset=utf-8`
- 统一响应：

```json
{ "code": 0, "message": "ok", "data": {} }
```

### 1.2 错误码

| code | 含义 | HTTP |
|---|---|---|
| 0 | 成功 | 200 |
| 1001 | 参数错误 | 400 |
| 1002 | 未登录/令牌失效 | 401 |
| 1003 | 无权限 | 403 |
| 1004 | 用户名已存在 | 409 |
| 1005 | 用户名或密码错误 | 401 |
| 1006 | 请求过于频繁（登录限流） | 429 |
| 2001 | 资源不存在 | 404 |
| 5000 | 服务器错误 | 500 |

### 1.3 时间与同步

- 服务端时间统一 UTC，ISO 8601（如 `2026-11-29T11:30:00.000Z`）。
- 客户端按设备本地时区展示。
- 所有用户数据表含 `updated_at`；事件/自定义入口含 `client_uuid`、`deleted_at`。
- 冲突按 **LWW（最后写入时间优先）**：
  - 套餐/应用明细/设置：集合级 LWW。
  - 事件/自定义入口：逐条 LWW + 软删除。
- 客户端时钟超前服务端 5 分钟以上的写入**拒绝**（code 1001），避免时钟漂移导致永远胜出。
- 趋势数据为设备本地数据，**不进入 snapshot**。

### 1.4 限流

- 全局限流：300 次/分钟/IP。
- 登录：5 次/分钟（IP + 用户名），超限返回 `1006`。

---

## 2. 鉴权接口

### 2.1 注册

`POST /api/auth/register`

```json
{
  "username": "demo_user",
  "password": "123456"
}
```

校验：

- 用户名 3–20 位，允许字母、数字、下划线、中文。
- 密码 ≥6 位。
- 服务端 bcrypt 加盐哈希，禁止明文。

成功：

```json
{
  "code": 0,
  "message": "ok",
  "data": { "id": 1, "username": "demo_user" }
}
```

失败：`1001` 参数错误；`1004` 用户名已存在。

### 2.2 登录

`POST /api/auth/login`

```json
{ "username": "demo_user", "password": "123456" }
```

成功：

```json
{
  "code": 0,
  "message": "ok",
  "data": {
    "token": "<jwt>",
    "expiresIn": "7d",
    "user": { "id": 1, "username": "demo_user" }
  }
}
```

失败：`1005` 用户名或密码错误；`1006` 请求过于频繁。

### 2.3 当前用户

`GET /api/auth/me`

```json
{
  "code": 0,
  "message": "ok",
  "data": { "id": 1, "username": "demo_user" }
}
```

失败：`1002` 未登录/令牌失效。

### 2.4 注销账号

`DELETE /api/auth/me`

```json
{ "password": "123456" }
```

- 需密码再次确认。
- 事务删除该用户全部业务数据与账号。
- 成功后该用户所有设备令牌失效。

成功：

```json
{ "code": 0, "message": "ok", "data": null }
```

失败：`1005` 密码错误。

---

## 3. 数据接口

### 3.1 拉取快照

`GET /api/data/snapshot`

```json
{
  "code": 0,
  "message": "ok",
  "data": {
    "serverTime": "2026-11-29T11:30:00.000Z",
    "periods": [
      {
        "period": "month",
        "carrier": "中国移动",
        "total": 30,
        "used": 12.4,
        "today": 0.42,
        "updatedAt": "2026-11-29T11:00:00.000Z"
      }
    ],
    "apps": [
      {
        "period": "month",
        "appName": "抖音",
        "gb": 4.6,
        "color": "#ef4444",
        "label": "抖",
        "hotspot": false,
        "sort": 0,
        "updatedAt": "2026-11-29T11:00:00.000Z"
      }
    ],
    "events": [
      {
        "clientUuid": "2f1c...",
        "title": "提交周报",
        "date": "2026-11-29",
        "time": "20:00",
        "done": false,
        "fired": false,
        "remindEnabled": true,
        "snoozeUntil": null,
        "createdAt": "2026-11-29T10:00:00.000Z",
        "updatedAt": "2026-11-29T10:00:00.000Z"
      }
    ],
    "customSites": [],
    "settings": {
      "intervalSec": 5,
      "dataWarn": 75,
      "battWarn": 40,
      "updatedAt": "2026-11-29T11:00:00.000Z"
    }
  }
}
```

说明：

- `events` / `customSites` 不返回已软删除记录。
- 趋势数据（设备流量/电量）仅存客户端本地，不在快照中。
- 服务端无数据时返回空数组与默认设置，由客户端初始化。

### 3.2 保存周期套餐

`PUT /api/data/periods`

```json
{
  "updatedAt": "2026-11-29T11:00:00.000Z",
  "items": [
    { "period": "day", "carrier": "中国移动", "total": 2, "used": 0.62, "today": 0.62 },
    { "period": "week", "carrier": "中国移动", "total": 10, "used": 4.2, "today": 0.68 },
    { "period": "month", "carrier": "中国移动", "total": 30, "used": 12.4, "today": 0.42 }
  ]
}
```

- 集合级 LWW：`updatedAt` 不新于服务端已存版本时忽略。
- 响应返回生效版本与 `serverTime`。

### 3.3 保存应用明细

`PUT /api/data/apps`

```json
{
  "updatedAt": "2026-11-29T11:00:00.000Z",
  "items": [
    { "period": "month", "appName": "抖音", "gb": 4.6, "color": "#ef4444", "label": "抖", "hotspot": false, "sort": 0 }
  ]
}
```

- 集合级 LWW。
- 自定义区间由客户端按 `days / 30` 从月数据折算，不上传。

### 3.4 保存事件

`PUT /api/data/events`

```json
{
  "items": [
    {
      "clientUuid": "2f1c...",
      "title": "提交周报",
      "date": "2026-11-29",
      "time": "20:00",
      "done": false,
      "fired": false,
      "remindEnabled": true,
      "snoozeUntil": null,
      "updatedAt": "2026-11-29T10:00:00.000Z",
      "deletedAt": null
    }
  ]
}
```

- 逐条 upsert（`user_id + client_uuid` 唯一）。
- `deletedAt` 非空表示软删除。
- 逐条 LWW：仅接受比服务端更新的 `updatedAt`。

### 3.5 保存设置

`PUT /api/data/settings`

```json
{
  "updatedAt": "2026-11-29T11:00:00.000Z",
  "intervalSec": 5,
  "dataWarn": 75,
  "battWarn": 40
}
```

- 集合级 LWW。
- 范围：`intervalSec` 2–60；`dataWarn`/`battWarn` 1–100。

### 3.6 新增自定义入口

`POST /api/data/custom-sites`

```json
{
  "clientUuid": "8a3d...",
  "name": "抖音",
  "url": "https://www.douyin.com",
  "sort": 0,
  "updatedAt": "2026-11-29T10:00:00.000Z"
}
```

- 名称 1–6 字；URL 必须为 http/https。
- `user_id + client_uuid` 幂等。

### 3.7 删除自定义入口

`DELETE /api/data/custom-sites/:id`

- `:id` 为服务端自增 ID 或客户端传 `client_uuid`（实现时二选一，S9 定稿）。
- 采用软删除，`deleted_at` 置为当前时间。

---

## 4. 实现进度

| 接口 | 阶段 | 状态 |
|---|---|---|
| `/health` | S1 | ✅ 已实现 |
| `/api/auth/*` | S2 | ✅ 已实现并完成联调 |
| `/api/data/*` | S9 | ✅ 已实现并完成双设备联调（快照 / LWW / 软删 / 时钟偏移拒绝 / 注销后令牌失效） |
