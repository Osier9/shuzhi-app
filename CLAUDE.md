# CLAUDE.md · 资源哨兵（Resource Sentinel）

> 本文件为项目级开发约定，供 AI 编码助手与开发者共同遵守。
> 修改代码前请先阅读本文件。需求细节见 `项目需求文档.md`。

---

## 1. 项目简介

**资源哨兵** 是一款**手机端专用**的资源使用总览 App，聚合展示手机流量、电量、事件待办与常用快捷入口，并提供定时提醒与资源告警能力。

- **客户端**：Flutter 安卓 App（最终产物为 APK）
- **服务端**：Node.js + Express + MySQL
- **数据**：账号登录后云端同步，多设备登录数据一致
- **界面参考**：`资源使用/原型存档/完整原型_登录+资源大屏.html`

---

## 2. 仓库结构

```
resource-sentinel/
├── CLAUDE.md                    # 本文件
├── app/                         # Flutter 客户端
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app.dart             # MaterialApp / 路由 / 主题
│   │   ├── core/                # 通用能力
│   │   │   ├── theme/           # 颜色、字体、组件主题
│   │   │   ├── constants/       # 常量
│   │   │   ├── utils/           # 工具函数（格式化、日期）
│   │   │   └── errors/          # 异常定义
│   │   ├── data/                # 数据层
│   │   │   ├── models/          # 数据模型
│   │   │   ├── local/           # 本地存储（sqflite / secure storage）
│   │   │   ├── remote/          # 网络请求（dio + API 封装）
│   │   │   └── repositories/    # 仓库（本地 + 远端合并）
│   │   ├── features/            # 功能模块
│   │   │   ├── auth/            # 登录注册
│   │   │   ├── dashboard/       # 资源大屏
│   │   │   ├── events/          # 事件待办
│   │   │   ├── alerts/          # 告警
│   │   │   ├── shortcuts/       # 快捷入口
│   │   │   └── settings/        # 设置
│   │   └── shared/              # 复用组件
│   │       ├── widgets/         # 卡片、圆环、条形图等
│   │       └── dialogs/         # 提醒弹窗等
│   ├── test/                    # 单元测试 / Widget 测试
│   └── pubspec.yaml
├── server/                      # Node.js 服务端
│   ├── src/
│   │   ├── index.js             # 入口
│   │   ├── config/              # 配置（env）
│   │   ├── routes/              # 路由
│   │   ├── controllers/         # 控制器
│   │   ├── services/            # 业务逻辑
│   │   ├── middlewares/         # 鉴权、错误处理
│   │   ├── models/              # 数据访问
│   │   └── utils/               # 工具
│   ├── migrations/              # 建表 SQL
│   ├── .env.example
│   └── package.json
└── docs/                        # 需求、接口、部署文档
```

---

## 3. 技术栈（强制约定）

### 3.1 客户端（Flutter）

| 用途 | 依赖 | 说明 |
|---|---|---|
| SDK | Flutter 3.50.x / Dart 3.14 | 已安装 |
| 状态管理 | `flutter_riverpod` | **统一使用 Riverpod**，不混用 Provider/GetX |
| 路由 | `go_router` | 集中式路由定义 |
| 本地数据库 | `sqflite` 或 `drift` | 二选一，**项目内只用一种** |
| 安全存储 | `flutter_secure_storage` | 存记住的密码、令牌 |
| 网络 | `dio` | 统一拦截器处理 token / 错误 |
| 外部唤起 | `url_launcher` + `android_intent_plus` | 打开网页、唤起微信/支付宝 |
| 本地通知 | `flutter_local_notifications` | 后台提醒兜底 |
| 电量 | `battery_plus` | 读取真实电量 |
| 设备信息 | `device_info_plus` / `connectivity_plus` | 设备状态 |
| 图表 | 自绘 `CustomPainter` 或 `fl_chart` | 趋势图、环形进度 |

### 3.2 服务端（Node.js）

| 用途 | 依赖 | 说明 |
|---|---|---|
| 运行时 | Node.js 20 LTS | |
| 框架 | `express` | |
| 数据库 | MySQL 8.x | |
| 数据访问 | `mysql2` 或 `prisma` | **项目内只用一种** |
| 鉴权 | `jsonwebtoken` | JWT |
| 密码哈希 | `bcrypt` | 加盐哈希，禁止明文 |
| 校验 | `zod` 或 `joi` | 入参校验 |
| 安全 | `helmet` + `cors` + `express-rate-limit` | |
| 日志 | `pino` 或 `morgan` | |
| 进程管理 | `pm2` | 生产部署 |

---

## 4. 通用开发要求

### 4.1 代码规范

- Dart 遵循 `flutter_lints` / `very_good_analysis`，**提交前必须 `flutter analyze` 零 error**
- JS 遵循 ESLint + Prettier
- 命名：类 `PascalCase`、变量/方法 `camelCase`、常量 `SCREAMING_SNAKE_CASE`（服务端）/ `camelCase`（Dart）
- **禁止**魔法数字，颜色、间距、阈值统一走 `core/constants` 与 `core/theme`
- 单文件建议不超过 400 行，超出须拆分

### 4.2 分层与职责

- **UI 层**：只负责渲染与用户交互，不含业务计算
- **状态层**：Riverpod Notifier，持有并变更状态
- **数据层**：Repository 统一封装"本地 + 远端"读写，UI 不直接调用 dio/sqflite
- **服务端**：route → controller → service → model 严格分层，业务逻辑不写在 controller

### 4.3 状态管理约定

- 使用 `NotifierProvider` / `AsyncNotifierProvider`
- 状态类使用不可变风格（`copyWith`）
- 禁止在 Widget 内直接 new Repository，统一通过 Provider 注入

### 4.4 数据处理约定

- 所有金额/流量使用 `num` 并在展示层格式化（GB ≥ 1 显示 GB，否则显示 MB）
- 日期时间统一使用 `DateTime`，存储用 ISO 8601
- 时区统一按设备本地时区
- **数据结构变更必须同步更新**：模型、本地表结构、服务端表结构、接口文档

### 4.5 网络与错误处理

- 所有请求统一走 `dio` 实例 + 拦截器
- 拦截器负责：附加 token、401 跳登录、错误信息标准化
- 网络失败必须有用户可理解的提示，禁止静默失败
- 离线时优先读本地缓存，并提示"当前离线"

### 4.6 安全要求（不可妥协）

- **密码禁止明文**：服务端 bcrypt 哈希；客户端"记住密码"用 `flutter_secure_storage`
- 接口全部需鉴权（除登录/注册），使用 JWT
- 全链路 HTTPS
- 所有 SQL 使用参数化查询，禁止字符串拼接
- 登录接口做失败限流（如 5 次/分钟）
- 不在日志中输出密码、token
- `.env` 不入库，提供 `.env.example`

### 4.7 UI / UX 要求

- 严格遵循原型视觉：深色科技蓝调（详见 5. 设计规范）
- 触控热区 ≥ 44×44 dp
- 间距使用 4 的倍数（4/8/12/16/24）
- 所有可点击元素需有按下反馈
- 表单错误就近展示
- 适配安全区域（`SafeArea`），刘海屏不遮挡内容
- 支持系统深色模式（当前仅深色）

### 4.8 性能要求

- 冷启动 ≤ 3 秒
- 列表使用 `ListView.builder` 懒加载
- 避免在 `build` 中做重计算；复杂绘制使用 `RepaintBoundary`
- 定时器/监听必须在 `dispose` 中释放，禁止内存泄漏

### 4.9 测试要求

- 核心工具函数（格式化、周期换算、时间比较）必须有单元测试
- 关键交互（登录、新增事件、提醒触发）建议有 Widget 测试
- 提交前本地跑通 `flutter test`

### 4.10 Git 规范

- 分支：`main`（稳定）、`dev`（开发）、`feature/xxx`
- 提交信息：`<type>(<scope>): <subject>`
  - type：`feat` / `fix` / `docs` / `style` / `refactor` / `perf` / `test` / `chore`
  - 示例：`feat(auth): 实现记住密码`
- 不提交：`build/`、`.dart_tool/`、`node_modules/`、`.env`、`*.apk`（除发布包）

---

## 5. 设计规范

### 5.1 颜色令牌

| 名称 | 色值 | 用途 |
|---|---|---|
| bg | `#07090f` | 页面背景 |
| panel | `rgba(17,24,39,.55)` | 卡片背景 |
| line | `rgba(96,165,250,.22)` | 边框 |
| lineStrong | `rgba(96,165,250,.45)` | 强调边框 |
| ink | `#e8f0ff` | 主文字 |
| inkDim | `#8ea3c4` | 次要文字 |
| inkFaint | `#5b6c8a` | 弱化文字 |
| blue | `#3b82f6` | 主色 |
| cyan | `#22d3ee` | 点缀/数值 |
| green | `#34d399` | 正常/成功 |
| amber | `#fbbf24` | 警告 |
| red | `#ef4444` | 危险 |
| violet | `#a78bfa` | 辅助图表 |

> 色值统一定义在 `app/lib/core/theme/colors.dart`，**禁止在组件中硬编码色值**。

### 5.2 字号与字重

| 用途 | 字号 | 字重 |
|---|---|---|
| 页面主标题 | 17 | 700 |
| 卡片标题 | 13 | 600 |
| 正文 | 12-14 | 400 |
| 辅助说明 | 10-11 | 400 |
| 大数值 | 23-26 | 700，等宽 |

### 5.3 圆角与间距

- 卡片圆角 14，弹窗圆角 18，按钮圆角 9-12，输入框 11
- 卡片内边距 13-14，卡片间距 10-12，页面内边距 12-14

### 5.4 动效

- 页面切换 380ms，曲线 `easeOutCubic`
- 数值变化 600-700ms
- 弹窗进入 300-350ms 缩放淡入
- 呼吸灯 1.8s 循环
- 必须尊重系统"减少动画"设置

---

## 6. 业务规则（务必遵守）

### 6.1 流量统计

- 日 / 周 / 月 **各自独立存储**一套套餐数据
- 概览页与明细页的周期筛选**互相独立**
- 自定义区间按天数折算：以月数据为基准 `(月值 / 30) × 天数`
- 运营商套餐额度**无法免授权自动获取**，由用户手动录入，界面需说明原因
- 本机移动数据消耗趋势可在用户授予“使用情况访问”权限后，通过系统 `NetworkStatsManager` 统计；未授权或设备不支持时回退手动估算并标注“估算”

### 6.2 告警阈值

| 项 | 警告 | 危险 |
|---|---|---|
| 流量 | ≥ 用户设置阈值（默认 75%） | ≥ 90% |
| 电量 | ≤ 用户设置阈值（默认 40%） | ≤ 20% |

- 告警弹窗**仅在等级升级时触发一次**，同级不重复弹

### 6.3 事件提醒

- 到点弹窗，按钮：「稍后提醒（5 分钟）」「知道了（标记完成）」
- 每个事件可设置“到点提醒”开关，关闭后只记录、不排通知、不弹窗
- 后台/App 关闭时使用本地通知（必做），需引导通知与精确闹钟权限
- 已提醒状态需持久化，重开不重复提醒
- 事件重新置为未完成后，允许再次提醒

### 6.4 快捷入口

- 微信/支付宝的支付码、出行码为**动态码，无法读取或嵌入**
- 一律采用 **Intent 唤起对方 App** 的方式
- 未安装或唤起失败时必须提示用户，禁止静默失败

### 6.5 数据同步

- 服务端为准，客户端登录后拉取快照
- 本地修改提交服务端
- 冲突处理：**最后写入时间优先（LWW）**

---

## 7. 接口约定

### 7.1 通用

- Base URL：`/api`
- 请求/响应：`application/json; charset=utf-8`
- 鉴权：请求头 `Authorization: Bearer <jwt>`
- 统一响应结构：

```json
{ "code": 0, "message": "ok", "data": {} }
```

- 错误码约定：

| code | 含义 |
|---|---|
| 0 | 成功 |
| 1001 | 参数错误 |
| 1002 | 未登录/令牌失效 |
| 1003 | 无权限 |
| 1004 | 用户名已存在 |
| 1005 | 用户名或密码错误 |
| 1006 | 请求过于频繁（登录限流） |
| 2001 | 资源不存在 |
| 5000 | 服务器错误 |

### 7.2 接口清单

| 方法 | 路径 | 说明 | 鉴权 |
|---|---|---|---|
| POST | `/api/auth/register` | 注册 | 否 |
| POST | `/api/auth/login` | 登录 | 否 |
| GET | `/api/auth/me` | 当前用户 | 是 |
| DELETE | `/api/auth/me` | 注销账号 | 是 |
| GET | `/api/data/snapshot` | 拉取全部数据 | 是 |
| PUT | `/api/data/periods` | 保存周期套餐 | 是 |
| PUT | `/api/data/apps` | 保存应用明细 | 是 |
| PUT | `/api/data/events` | 保存事件 | 是 |
| PUT | `/api/data/settings` | 保存设置 | 是 |
| POST | `/api/data/custom-sites` | 新增自定义入口 | 是 |
| DELETE | `/api/data/custom-sites/:id` | 删除自定义入口 | 是 |

---

## 8. 开发命令

### 8.1 客户端

```bash
cd app
flutter pub get                 # 拉取依赖
flutter analyze                 # 静态检查（必须 0 error）
flutter test                    # 单元测试
flutter run -d <device>         # 真机/模拟器调试
flutter build apk --release     # 打包 APK
```

### 8.2 服务端

```bash
cd server
npm install
cp .env.example .env            # 配置数据库与 JWT 密钥
npm run migrate                 # 建表
npm run dev                     # 开发模式
npm start                       # 生产模式
```

### 8.3 环境变量（服务端）

| 变量 | 说明 |
|---|---|
| PORT | 服务端口 |
| DB_HOST / DB_PORT / DB_USER / DB_PASSWORD / DB_NAME | MySQL 连接 |
| JWT_SECRET | JWT 签名密钥（必须足够随机） |
| JWT_EXPIRES_IN | 令牌有效期，如 7d |
| CORS_ORIGIN | 允许来源 |

---

## 9. 环境现状

| 项 | 状态 |
|---|---|
| Flutter 3.50.1 | ✅ 已装 `C:\Users\Administrator\AppData\Local\flutter` |
| Dart 3.14.0 | ✅ 随 Flutter |
| JDK 21 | ✅ `C:\Users\Administrator\AppData\Local\jdk-21.0.2` |
| Android SDK | ✅ `C:\Users\Administrator\AppData\Local\Android\Sdk`（platforms: android-36 / android-37.0，build-tools: 36.0.0，NDK 28.2.13676358） |
| ANDROID_HOME | ⚠️ 未设置，建议配置 |
| 安卓模拟器 | ✅ `Medium_Phone_API_37.0`，已安装并验证 debug APK |
| Node.js | ✅ 已装 |
| MySQL | ✅ MySQL 8.0 已安装并监听 3306，`server/.env` 已配置（密码不入库） |

> 构建注意：`androidx.core:core-ktx:1.19.0` 要求 `compileSdk = 37`，`app/android/app/build.gradle.kts` 已固定；AGP 自动安装 SDK 组件可能因网络中断失败，必要时用 SDK 管理器手动补装。

---

## 10. AI 助手协作约定

1. **先读文档再动手**：需求以 `项目需求文档.md` 为准，本文件为技术约定。
2. **不擅自扩大范围**：不做需求未要求的功能；发现需求缺口先提出，不自行决定。
3. **改动要完整**：涉及数据结构的改动，必须同步模型、本地表、服务端表、接口、文档。
4. **不破坏现有约定**：颜色、常量、分层、依赖选型必须遵循本文件。
5. **提交前自检**：`flutter analyze` 零错误、`flutter test` 通过。
6. **不确定就问**：涉及产品决策（如交互方式、字段含义）时先确认。
7. **中文优先**：界面文案、提示语、注释使用中文。
8. **安全底线**：任何时候不得引入明文密码、硬编码密钥、拼接 SQL。
9. **小步提交**：每次改动聚焦一件事，提交信息清晰。
10. **说明变更**：完成任务时简要说明改了什么、影响范围、如何验证。

---

## 11. 常见陷阱

| 陷阱 | 正确做法 |
|---|---|
| 在 Widget 里直接发请求 | 通过 Provider → Repository |
| 硬编码颜色 `Color(0xFF22D3EE)` | 使用 `AppColors.cyan` |
| 定时器忘记 dispose | `dispose()` 中 cancel |
| 周期数据混用一套 | 日/周/月分表分键存储 |
| 概览与明细共用筛选状态 | 两套独立状态 |
| 告警每 5 秒弹一次 | 记录等级，仅升级时弹 |
| 密码明文存本地 | `flutter_secure_storage` |
| 试图嵌入微信付款码 | Intent 唤起，无法嵌入 |
| 中文路径建 Flutter 项目 | 使用英文路径 |

---

## 12. 变更记录

| 版本 | 日期 | 说明 |
|---|---|---|
| v1.0 | 2026-11-29 | 初版，建立技术栈与通用要求 |
| v1.1 | 2026-11-29 | 趋势改为设备实际数据统计；提醒增加事件开关与后台通知；新增 1006 错误码 |
