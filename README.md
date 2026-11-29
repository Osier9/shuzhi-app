# 资源哨兵 · Resource Sentinel

手机端资源使用总览 App：聚合流量、电量、事件待办、告警与快捷入口，数据登录后云端同步。

- 客户端：Flutter 安卓 App（最终产物 APK）
- 服务端：Node.js + Express + MySQL
- 当前阶段：**S1 工程骨架与设计系统**

## 目录结构

```
resource-sentinel/
├── app/                    # Flutter 客户端
│   ├── lib/
│   │   ├── app/            # 应用入口与路由
│   │   ├── core/           # 主题、常量、工具、异常
│   │   ├── data/           # 模型、本地库、网络、仓库（S4/S9 填充）
│   │   ├── features/       # auth / dashboard / events / alerts...
│   │   └── shared/         # 通用组件与弹窗
│   └── test/
├── server/                 # Node.js 服务端
│   ├── src/
│   │   ├── config/         # env、数据库连接
│   │   ├── middlewares/    # 错误处理、鉴权（S2）
│   │   ├── routes/         # 健康检查、API 路由
│   │   ├── services/       # 业务逻辑（S2/S9）
│   │   └── utils/          # 日志、响应
│   ├── migrations/         # 建表 SQL
│   └── scripts/migrate.js
├── docs/                   # 接口、表结构、阶段计划
├── 原型存档/               # 交互原型
├── CLAUDE.md               # 项目开发约定
└── 项目需求文档.md
```

> Flutter 工程放在英文路径，避免中文路径导致的 Gradle/Dart 构建问题。

## 环境要求

| 项 | 版本 | 当前状态 |
|---|---|---|
| Flutter | 3.50.x / Dart 3.14 | ✅ 3.50.1 |
| JDK | 21 | ✅ |
| Android SDK | API 37（platforms 36/37、build-tools 36、NDK 28.2.13676358） | ✅ |
| Node.js | 20 LTS+ | ✅ 22.22.2 |
| MySQL | 8.0 | ✅ 已安装并监听 3306（`server/.env` 需填 DB_PASSWORD） |
| 安卓设备/模拟器 | Android 8.0+ | ✅ 模拟器 API 37.0 验证通过 |

> `app/android/app/build.gradle.kts` 中 `compileSdk = 37`：插件依赖的 `androidx.core:core-ktx:1.19.0` 要求以 API 37 编译，低于 37 会在 `checkDebugAarMetadata` 失败。

## 快速开始

### 客户端

```bash
cd app
flutter pub get
flutter analyze
flutter test
flutter run -d <device>
```

### 服务端

```bash
cd server
cp .env.example .env
npm install
npm run migrate     # 需要 MySQL 已启动
npm run dev
```

健康检查：`GET http://127.0.0.1:3000/health`

```json
{ "code": 0, "message": "ok", "data": { "status": "ok", "database": "up" } }
```

## S1 完成情况

- [x] Flutter 工程与依赖
- [x] 主题令牌、间距/圆角/动效令牌
- [x] 通用组件：背景、卡片、节标题、周期 tabs、环形进度、电池、按钮、输入框、弹窗、Toast、空状态、圆点
- [x] 登录占位页 + 三页大屏骨架 + 路由
- [x] `flutter analyze` 0 error
- [x] `flutter test` 全部通过
- [x] Express 服务端骨架、统一响应、错误处理、日志、限流
- [x] MySQL 初始迁移脚本与迁移执行器
- [x] 接口契约与表结构文档
- [x] debug APK 构建成功（`app/build/app/outputs/flutter-apk/app-debug.apk`）
- [x] 模拟器安装验证：登录占位页 → 大屏三页（概览/明细/告警）渲染正常
- [ ] `npm run migrate` 实跑（阻塞：`server/.env` 尚未填写 MySQL 密码）

## S2 完成情况

- [x] 服务端注册/登录/当前用户/注销账号接口（zod 校验、bcrypt 12 轮、JWT）
- [x] 登录失败限流：5 次/分钟（IP + 用户名），超限 429 / `1006`（已实测）
- [x] 客户端 Dio 实例与拦截器：自动附加令牌、401 触发登出、错误信息标准化
- [x] 登录页：字段校验、密码显隐、记住密码、服务端错误就近展示
- [x] 注册页：用户名规则、密码强度、确认密码、条款勾选
- [x] 启动恢复登录态（`/api/auth/me`）、退出登录二次确认
- [x] 令牌与记住密码存入 `flutter_secure_storage`
- [x] `flutter analyze` 0 error；`flutter test` 19 项通过
- [x] 数据库迁移执行成功，密码为 bcrypt 哈希
- [x] 服务端全链路实测：注册 / 重复用户名 1004 / 错误密码 1005 / 登录 / me / 注销后 1002
- [x] 客户端网络层真实联调（`test/live/auth_api_live_test.dart`）

```bash
# 需先启动 server
flutter test --dart-define=LIVE_API=true test/live/auth_api_live_test.dart
```

### 客户端接口地址

默认 `http://10.0.2.2:3000/api`（Android 模拟器访问宿主机）。真机调试：

```bash
flutter run --dart-define=API_BASE_URL=http://<局域网 IP>:3000/api
```

调试包已允许明文 HTTP；发布包必须使用 HTTPS。

## 文档

- [开发阶段与模块拆分](docs/开发阶段与模块拆分.md)
- [接口文档](docs/api.md)
- [数据库表结构](docs/schema.md)
- [项目需求文档](项目需求文档.md)
- [开发约定](CLAUDE.md)

## 下一步

1. 在 `server/.env` 填写 MySQL 密码，执行 `npm run migrate`，完成鉴权接口联调。
2. 启动模拟器验证注册 → 登录 → 退出 → 记住密码全链路。
3. 进入 S3：大屏框架与静态视觉还原。
