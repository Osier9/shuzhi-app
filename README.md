# 资源哨兵 · Resource Sentinel

手机端资源使用总览 App：聚合流量、电量、事件待办、告警与快捷入口，数据登录后云端同步。

- 客户端：Flutter 安卓 App（最终产物 APK）
- 服务端：Node.js + Express + MySQL
- 当前阶段：**S7 明细与趋势**

## 目录结构

```
resource-sentinel/
├── app/                    # Flutter 客户端
│   ├── lib/
│   │   ├── app/            # 应用入口与路由
│   │   ├── core/           # 主题、常量、工具、异常
│   │   ├── data/           # 模型、sqflite 本地库、网络、Repository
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
- [x] `npm run migrate` 实跑（S2 阶段已完成）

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

## S3 完成情况

- [x] 三页大屏（概览 / 明细 / 告警）横向滑动、圆点指示、键盘左右键切换
- [x] 顶部栏：品牌标识、实时时钟、用户名与退出登录
- [x] 概览页：流量环形进度、日/周/月/自定义四档、编辑套餐入口、设备电量、设备状态、事件待办录入
- [x] 明细页：应用流量排行（彩色图标、热点标记、归一化条形）、自绘趋势图、独立周期筛选
- [x] 告警与快捷页：告警中心、三组快捷入口、添加自定义网站
- [x] 弹窗：套餐设置、偏好设置、自定义网站（套餐保存已在 S4 接入，其余留待 S8）
- [x] 自定义区间按 30 天折算，概览与明细周期状态互相独立
- [x] 记住上次浏览页（S4 已迁移至本地库 `settings.last_page`）
- [x] 模拟器实机验证：登录 → 三页 → 弹窗 → 周期独立 → 重新打开恢复上次页面
- [x] `flutter analyze` 0 error；`flutter test` 24 项通过（1 项联调默认跳过）

> 调试包在 `app/android/app/src/debug/AndroidManifest.xml` 关闭 Impeller：本机模拟器 SwiftShader 下 Impeller 会触发 qemu 段错误，发布包不受影响。

## S4 完成情况

- [x] 数据模型：`PeriodPlan`、`AppUsage`、`EventItem`、`CustomSite`、`UserSettings`、`TrendPoint`、`BatterySample`、`DashboardSnapshot`
- [x] sqflite 本地库 v1：`period_plans`、`app_usages`、`events`、`custom_sites`、`settings`、`trend_points`、`battery_samples`、`sync_meta`
- [x] 预留同步字段：`updated_at`、`dirty`、`deleted_at`、`client_uuid`；S9 接入云同步
- [x] Repository：周期套餐、应用明细、事件、自定义入口、设置、趋势，远端网关留桩
- [x] 首次启动写入日/周/月三套演示数据，界面标注“示例”，保存套餐后自动转为真实数据
- [x] 概览与明细周期 Provider 完全独立，选择与自定义区间持久化，重开 App 恢复
- [x] 流量卡读取本地数据：环形进度、总量/已用/剩余/今日用量；自定义按 30 天折算并显示“区间用量”
- [x] 编辑套餐：校验、运营商选择、今日留空按已用 / 30 估算、保存写库且不影响日/周
- [x] 运营商营业厅：移动/联通/电信官网 `url_launcher` 唤起，“其他”给出提示
- [x] 单元测试覆盖格式化、区间天数、折算、日/周/月独立读写、设置持久化、重开不丢数据
- [x] `flutter analyze` 0 error；`flutter test` 41 项通过（1 项联调默认跳过）
- [x] 模拟器实机验证：编辑月套餐 → 日/周不受影响 → 重启恢复数据与周期选择 → 自定义折算 → 营业厅唤起

> 本地库测试使用 `sqflite_common_ffi`，无需 Android 设备即可跑 Repository 用例。

## S5 完成情况

- [x] 真实电量：`battery_plus` 读取电量/充电状态/充满状态，状态变化监听 + 5s 轮询兜底
- [x] 剩余可用时间估算：内存采样（变化即记 + 15min 兜底间隔，最多 200 条），按 2h 窗口下降速率推算，封顶 24h；采样不足显示“采样不足”
- [x] 演示数据标注：插件不可用/无权限时回退演示值并显示“示例”标签
- [x] 设备状态真实化：网络（`connectivity_plus` Wi-Fi/移动/以太网/断开）、屏幕分辨率（物理 + 逻辑）、存储（`device_info_plus` 真实磁盘总/可用）
- [x] 事件待办完整增删：新增（标题 ≤60 字校验）、勾选完成/取消、软删除；排序规则（未完成优先 → 时间升序 → 完成置底）
- [x] 提醒元数据：日期/时间选择、到点提醒开关（无时间时禁用）、待提醒/提醒开启/不提醒状态标签、逾期琥珀色高亮
- [x] 完成即重置提醒状态（fired=true、清除稍后提醒）；重新置为未完成允许再次提醒
- [x] 跨页快捷入口：告警页「记录事件」→ 跳回概览页并聚焦事件输入框
- [x] 事件持久化：重启 App 后事件与完成状态完整恢复；每分钟轮询刷新到点状态
- [x] 单元测试：电量估算规则、事件排序/到点/完成切换规则、TodoCard 增删勾选 Widget 测试
- [x] `flutter analyze` 0 error；`flutter test` 68 项通过（1 项联调默认跳过）
- [x] 模拟器实机验证：真实电量 100% 充电中、Wi-Fi/屏幕/存储真实值、增删事件、重启持久化、勾选完成流转、跨页聚焦

## S6 完成情况

- [x] 前台到点弹窗：`ReminderController` 每 5 秒扫描 + 事件变化即扫，队列逐条弹出
- [x] 弹窗（`ReminderDialog`）：事件图标、“事件提醒”标签、标题、“你设置的事件到点啦”、提醒时间；双按钮「稍后提醒（5 分钟）」「知道了（标记完成）」；禁止遮罩/返回键关闭，必须明确选择
- [x] 提醒状态机（`ReminderRules` 纯函数）：弹出即 `fired=1` 防重开重复弹；稍后置 `snooze_until=now+5min`；「知道了」标记完成并清空等待；取消完成重置允许再次提醒
- [x] 后台通知（`flutter_local_notifications` v23）：仅为开启提醒且有时间的未完成事件排通知；完成/删除/关开关自动取消；`exactAllowWhileIdle` 失败自动降级 `inexactAllowWhileIdle`
- [x] Android 13+ 通知权限启动时申请（实测弹窗），拒绝时 Toast 提示后台收不到提醒
- [x] 时区初始化（`flutter_timezone` + `timezone`）；点击通知回 App 直接弹出提醒；冷启动由通知唤起同样处理
- [x] 插件调用全部容错降级：插件缺失/权限被拒/时区失败不影响前台弹窗提醒
- [x] 测试：状态机 12 项（到点/稍后/确认/重开/取消完成/关开关）、弹窗 Widget 5 项（内容/双按钮/遮罩与返回键拦截/告警无稍后）
- [x] `flutter analyze` 0 error；`flutter test` 85 项通过（1 项联调默认跳过）
- [x] 模拟器实机验证：权限弹窗授权 → 添加 20:48 事件（20:50 添加已过期立即补弹）→ 稍后 5 分钟 → 杀进程重开不重复弹 → 重开后稍后期满补弹 → 「知道了」完成置底
- [x] OPPO A35 真机验证（Android 10）：登录 → 添加事件 → 到点前台弹窗准时弹出 → 取消完成立即补弹 → 稍后提醒重新排精确闹钟（RTC_WAKEUP）→ 取消完成状态流转正确
- [ ] 真机后台通知送达：ColorOS 电池管控在息屏时拦截 AlarmManager 广播（广播记录 `disp=1970-01-01` 未派发）；已确认需在系统设置中开启通知、加入电池优化白名单并允许自启动，最终送达待手动验证

> 真机弹窗已知 UI 问题：双按钮文案在 720×1600 小屏右侧溢出 19px，待修复。

## S7 完成情况

- [x] 明细页趋势卡真实化：`TrendController` 按 `detailPeriodProvider` 周期加载，与概览周期完全隔离
- [x] 流量趋势真实统计：MethodChannel（`resource_sentinel/traffic_stats`）封装 Android `NetworkStatsManager`，仅统计移动数据（不含 Wi-Fi），按小时/天/周分桶加权聚合
- [x] 权限引导：`PACKAGE_USAGE_STATS` 声明 + App 内「授权真实统计」按钮跳转系统“使用情况访问”页；未授权/设备不支持/查询失败时回退按“月”套餐折算估算并标注「估算」徽标
- [x] 授权后标签切换为「真实统计」；模拟器实测：授权前估算钟形曲线 → 授权后真实用量曲线（日视图早高峰峰值、月视图第 4 周爬升）
- [x] 电量趋势：`BatteryController` 采样落库（新增 `battery_samples` 仓库，重启后恢复历史采样），按周期分桶绘制紫色虚线；无采样时隐藏电量线
- [x] 趋势落库缓存（`trend_points` 表），真实统计成功时写入
- [x] 趋势卡空态（数据不足）、时间轴标签（日 24 桶 / 周 7 桶 / 月 4 桶 / 自定义按天，>31 天按周聚合）、RepaintBoundary 保留
- [x] 修复：自定义区间趋势窗口按所选起止计算（此前误以当前时刻为终点）；≤31 天按天分桶
- [x] 单元测试：趋势窗口/标签/标题、流量桶加权聚合（跨界折算、窗口裁剪、总量守恒）、电量分桶、采样窗口过滤、`BatterySampleRepository` 增删
- [x] `flutter analyze` 0 error；`flutter test` 107 项通过（1 项联调默认跳过）
- [x] 模拟器实机验证：日/周/月/自定义四档趋势、估算→真实统计切换、授权入口跳转系统设置、授权后真实曲线、杀进程重启后周期与趋势恢复

## S8 完成情况

- [x] 告警规则纯函数（`AlertRules`）：流量 ≥90% 危险 / ≥阈值（默认 75%）警告；电量 ≤20% 危险 / ≤阈值（默认 40%）警告；充电中与示例数据不产生电量告警；到点待办以警告条目进列表
- [x] 告警中心真实化：`AlertController` 监听套餐/电量/事件/设置四个 Provider + 15s 定时兜底重算；列表按等级着色（危险红/警告琥珀/正常绿），标题右侧计数徽标（不含"一切正常"）
- [x] 升级弹窗去重：`shouldNotify` 仅升级弹一次；`sync_meta` 持久化 `alert_last_level:<流量/电量>`，重启后同级不再弹；「稍后提醒」5 分钟后重弹同一告警（复用 `ReminderDialog`）
- [x] 快捷入口真实唤起（`AppLauncher`）：支付宝/微信/扫一扫/地图导航（geo:）/流量开关/省电设置/日历/计算器；运营商四入口 + 话费充值走系统浏览器官方站点；`LaunchResult` 区分未安装（提示"未检测到 App，请先安装"）与失败（提示唤起失败），禁止静默失败
- [x] Android 11+ 包可见性：`AndroidManifest.xml` 声明微信/支付宝包名、launcher intent、geo/weixin/alipays scheme `<queries>`
- [x] 自定义网站：名称 1–6 字 + 网址自动补全协议 + 合法性校验（非 http 协议、无点主机、含空格拒绝）；保存后追加到第一组可打开；长按删除二次确认；软删持久化
- [x] 设置真实化：刷新间隔（2–60 秒）、流量/电量告警阈值（1–100%）表单就地校验、保存即生效并云端同步；失败回滚并提示
- [x] 重置全部数据：二次确认后事务清空业务表（套餐/应用明细/事件/自定义入口/趋势/电量采样/同步元数据）→ 恢复默认设置 → 重新播种演示数据；保留登录态
- [x] 单元测试：告警等级边界、升级去重（首次/同级/降级/升级/none）、collect 组合；URL 规范化与合法性 8 项
- [x] `flutter analyze` 0 error；`flutter test` 131 项通过（1 项联调默认跳过）
- [x] 模拟器实机验证：设置保存（85/10 生效）、告警中心计数 1 + 琥珀警告条目、资源告警升级弹窗、微信 Intent 弹出系统选择框（模拟器无微信）
- [x] OPPO 真机（PEFM00/Android 10）验证：登录 → 告警页「一切正常」→ 快捷启动三组入口完整渲染（常用 8 + 运营商 4 + 功能 4）
- [ ] 真机待验证：微信/支付宝真实唤起（设备未装）、告警升级弹窗（需电量低于阈值）、稍后提醒重弹、重启后同级不重复弹

## S9 完成情况

- [x] 服务端数据接口 7 条（`routes/data.js`）：GET `/api/data/snapshot`、PUT `periods|apps|events|settings`、POST/DELETE `custom-sites`；全部 JWT 鉴权，zod 入参校验
- [x] LWW 冲突处理：套餐/应用/设置为集合级（`MAX(updated_at)` 比较）；事件/自定义入口为逐条（`client_uuid` 幂等 + 逐条比较），同刻写入按 `<=` 拒绝旧数据
- [x] 软删除同步：事件/自定义入口 `deleted_at`，删除不会在多设备"复活"
- [x] 时钟漂移防护：客户端时间超前服务端 >5 分钟的写入**拒绝**（code 1001），不做夹紧（夹紧会使被拒写入永远最新、覆盖正常数据）
- [x] 注销后令牌失效：`requireAuth` 验签后查 `users` 表存在性，用户已删返回 1002
- [x] MySQL DATETIME 兼容：所有可空时间字段统一转 `Date`/`null`（拒绝 `Z` 后缀字符串直接入参）
- [x] 客户端同步引擎（`SyncController`）：登录/恢复会话 → 同步；本地写库 → `dirty=1` 防抖 1.5s 推送；`connectivity_plus` 网络恢复 → 自动 flush；`sync_meta` 持久化 `last_synced_at`；并发保护（busy 时挂起待执行）
- [x] 快照合并：套餐按周期覆盖、应用整组替换、事件/自定义入口逐条 `isAfter` 合并、设置仅覆盖服务端字段（界面列保留本地）
- [x] 同步状态徽标：已同步 HH:mm / 同步中 / 当前离线 / 同步失败 / 未同步
- [x] 离线能力：无网启动读本地缓存并提示"当前离线"，离线修改入 dirty 队列，恢复网络自动推送
- [x] 单元测试：快照解析、空快照、settings 默认值回落、EventItem JSON 往返（软删/提醒字段）等 6 项
- [x] `flutter analyze` 0 error；`flutter test` 137 项通过（1 项联调默认跳过）
- [x] 服务端冒烟：13 项断言全过（注册/登录/快照/各 PUT/软删/越权/时钟偏移 1001/注销后 1002）
- [x] 双设备联调（模拟器 = 设备 B，curl 模拟设备 A）：A→B 拉取一致（套餐 40GB/13.5GB + 事件）；B→A 推送（UI 添加事件防抖上云）；断网徽标"当前离线"、离线勾选完成、恢复网络自动同步（服务端 `done=true`）
- [ ] 真机（设备 A）端到端复核：OPPO 真机登录 syncdev 拉取一致（APK 已装、`adb reverse` 已配，待设备解锁）

## S10 完成情况（进行中）

- [x] release 签名：keystore（`release-key.jks`，别名 `resource-sentinel`，密码见 `android/key.properties`，均不入库）；`build.gradle.kts` 读取 key.properties，缺省回退 debug 签名
- [x] 版本号 1.0.0+2；release APK 构建通过（53.7MB）
- [x] 签名验证：apksigner 确认 v2/v3 证书 `CN=Resource Sentinel`
- [x] 产物记录：`app-release.apk` SHA-256 = `6a1f9491bd3f7ae33990ec7d64f074368a6dc52b96a91f723500ba194f6750ec`（--dart-define=API_BASE_URL=http://127.0.0.1:3000/api 联调环境）
- [x] 部署文档 [docs/deployment.md](docs/deployment.md)：Nginx + PM2 + MySQL、HTTPS、备份、升级回滚、安全清单
- [x] 修复 S9 联调发现的 LWW bug：新设备示例数据（demo=1，updatedAt=播种时刻）挡住服务端真实数据 → 播种改固定过去时间戳 + 合并时 demo 行无条件让位；真机/模拟器双端复验一致
- [x] 真机（OPPO PEFM00 / Android 10）release 版验证：安装、登录 syncdev、自动同步（40.00 GB 套餐 + 2 条事件与模拟器完全一致）
- [x] 修复小屏弹窗溢出：按钮内容 `FittedBox(scaleDown)`，720×1600 双按钮不再溢出；`flutter analyze` 0 error、`flutter test` 137 项通过
- [x] 验收报告 [docs/test-report.md](docs/test-report.md)：验收标准 1–13 逐项结论（10 通过 + 3 有条件通过）、4 项例外（E1–E4）、质量门禁实测、上线检查清单
- [ ] 待办：多厂商真机矩阵（小米/华为/vivo/三星）、ColorOS 后台通知白名单、生产 HTTPS 环境构建与部署

## 文档

- [开发阶段与模块拆分](docs/开发阶段与模块拆分.md)
- [接口文档](docs/api.md)
- [数据库表结构](docs/schema.md)
- [部署文档](docs/deployment.md)
- [验收报告](docs/test-report.md)
- [项目需求文档](项目需求文档.md)
- [开发约定](CLAUDE.md)

## 下一步

1. S10 收尾：生产环境构建部署（E4）、微信/支付宝真机唤起复核（E1）、ColorOS 后台通知白名单验证（E2）、多厂商真机矩阵（E3）。
2. S6 遗留：真机后台通知送达（ColorOS 电池白名单）。
