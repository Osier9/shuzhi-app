# 资源哨兵 · 服务端部署文档

> 目标环境：Linux 服务器（Ubuntu 22.04+ 为例），Node.js 20 LTS + MySQL 8.x + Nginx + PM2。

## 1. 组件与端口

| 组件 | 端口 | 说明 |
|---|---|---|
| Nginx | 80/443 | 反向代理 + HTTPS 终止 |
| Node.js (PM2) | 127.0.0.1:3000 | 仅监听本机，外部不可直连 |
| MySQL | 127.0.0.1:3306 | 仅监听本机 |

## 2. 准备

```bash
# Node.js 20 LTS（NodeSource）
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs mysql-server nginx pm2

# MySQL 建库与账号（参数化交给应用，此处只建库）
sudo mysql -e "CREATE DATABASE resource_sentinel CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
sudo mysql -e "CREATE USER 'ressentinel'@'localhost' IDENTIFIED BY '<强密码>';"
sudo mysql -e "GRANT SELECT,INSERT,UPDATE,DELETE ON resource_sentinel.* TO 'ressentinel'@'localhost';"
```

## 3. 应用部署

```bash
git clone <仓库地址> /srv/resource-sentinel
cd /srv/resource-sentinel/server
npm ci --omit=dev
```

### 3.1 环境变量

```bash
cp .env.example .env
vim .env
```

| 变量 | 生产要求 |
|---|---|
| NODE_ENV | `production` |
| PORT | `3000` |
| DB_HOST/DB_PORT | `127.0.0.1` / `3306` |
| DB_USER/DB_PASSWORD | 专用账号（如 `ressentinel`），不用 root |
| DB_NAME | `resource_sentinel` |
| JWT_SECRET | `node -e "console.log(require('crypto').randomBytes(48).toString('base64url'))"` 生成，**必须足够随机** |
| JWT_EXPIRES_IN | 如 `7d` |
| CORS_ORIGIN | App 不发 Origin，保持 `*` 或填反代域名 |
| LOG_LEVEL | `info` |

- `.env` 权限收紧：`chmod 600 .env`；**不入库**（仓库只提供 `.env.example`）。
- 生产环境 `JWT_SECRET` 未设置或仍为示例值时应用会拒绝启动。

### 3.2 建表与启动

```bash
npm run migrate          # 执行 migrations/001_init.sql
pm2 start src/index.js --name resource-sentinel
pm2 save
pm2 startup              # 开机自启
```

## 4. Nginx 反向代理 + HTTPS

```nginx
server {
    listen 443 ssl http2;
    server_name api.example.com;

    ssl_certificate     /etc/letsencrypt/live/api.example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/api.example.com/privkey.pem;

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        client_max_body_size 1m;
    }
}

server {
    listen 80;
    server_name api.example.com;
    return 301 https://$host$request_uri;   # 全链路 HTTPS
}
```

```bash
sudo certbot --nginx -d api.example.com    # Let's Encrypt 证书
```

## 5. 客户端对接

- 生产 APK 以 `--dart-define=API_BASE_URL=https://api.example.com/api` 构建：

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com/api
```

- 产物：`app/build/app/outputs/flutter-apk/app-release.apk`（默认合并 ABI）。
- 记录 SHA-256：`sha256sum app-release.apk`，写入发布记录。

## 6. 运维

### 6.1 日志

- 应用日志：PM2 管理（`pm2 logs resource-sentinel`）。
- 日志轮转：`pm2 install pm2-logrotate`（默认按大小轮转）。
- 约定：应用日志**不输出密码与 token**（已在代码层保证）。

### 6.2 备份

```bash
# 每日 02:30 备份数据库，保留 14 天
30 2 * * * mysqldump -u ressentinel -p'<密码>' --single-transaction resource_sentinel | gzip > /var/backups/ressentinel/$(date +\%F).sql.gz
```

### 6.3 健康检查

```bash
curl -fsS http://127.0.0.1:3000/health   # 期望 {"code":0,...}
```

### 6.4 升级与回滚

```bash
cd /srv/resource-sentinel && git pull
cd server && npm ci --omit=dev && npm run migrate
pm2 restart resource-sentinel
# 回滚：git checkout <上一版本 tag/commit> 后重复上述命令
```

## 7. 安全清单

- [ ] `.env` 权限 600，不入库；JWT_SECRET 为 64+ 位随机串
- [ ] MySQL 仅监听 127.0.0.1，专用账号最小权限
- [ ] Node/MySQL 不暴露公网，仅 Nginx 80/443 对外
- [ ] HTTPS 证书有效且 80 强制跳转
- [ ] 登录接口限流已启用（express-rate-limit，5 次/分钟）
- [ ] 应用日志无密码/token
