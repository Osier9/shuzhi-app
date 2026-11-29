-- 资源哨兵 · 初始表结构（MySQL 8.x）
-- 时间统一使用 UTC 存储，客户端按本地时区展示。

CREATE TABLE IF NOT EXISTS `users` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `username` VARCHAR(50) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_users_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `period_plans` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `period` ENUM('day', 'week', 'month') NOT NULL,
  `carrier` VARCHAR(20) NOT NULL DEFAULT '中国移动',
  `total` DECIMAL(10, 2) NOT NULL DEFAULT 0,
  `used` DECIMAL(10, 2) NOT NULL DEFAULT 0,
  `today` DECIMAL(10, 2) NOT NULL DEFAULT 0,
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_period_plans_user_period` (`user_id`, `period`),
  CONSTRAINT `fk_period_plans_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `app_usages` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `period` ENUM('day', 'week', 'month') NOT NULL,
  `app_name` VARCHAR(50) NOT NULL,
  `gb` DECIMAL(10, 2) NOT NULL DEFAULT 0,
  `color` VARCHAR(10) NOT NULL DEFAULT '#22d3ee',
  `label` VARCHAR(4) NOT NULL DEFAULT '',
  `hotspot` TINYINT(1) NOT NULL DEFAULT 0,
  `sort` INT NOT NULL DEFAULT 0,
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `idx_app_usages_user_period` (`user_id`, `period`),
  CONSTRAINT `fk_app_usages_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `events` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `title` VARCHAR(200) NOT NULL,
  `date` DATE NOT NULL,
  `time` TIME NULL,
  `done` TINYINT(1) NOT NULL DEFAULT 0,
  `fired` TINYINT(1) NOT NULL DEFAULT 0,
  `remind_enabled` TINYINT(1) NOT NULL DEFAULT 1,
  `snooze_until` DATETIME(3) NULL,
  `reminded_at` DATETIME(3) NULL,
  `client_uuid` CHAR(36) NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  `deleted_at` DATETIME(3) NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_events_user_client_uuid` (`user_id`, `client_uuid`),
  KEY `idx_events_user_date` (`user_id`, `date`),
  CONSTRAINT `fk_events_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `custom_sites` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `name` VARCHAR(20) NOT NULL,
  `url` VARCHAR(500) NOT NULL,
  `sort` INT NOT NULL DEFAULT 0,
  `client_uuid` CHAR(36) NOT NULL,
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  `deleted_at` DATETIME(3) NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_custom_sites_user_client_uuid` (`user_id`, `client_uuid`),
  KEY `idx_custom_sites_user_sort` (`user_id`, `sort`),
  CONSTRAINT `fk_custom_sites_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `user_settings` (
  `user_id` BIGINT UNSIGNED NOT NULL,
  `interval_sec` INT NOT NULL DEFAULT 5,
  `data_warn` INT NOT NULL DEFAULT 75,
  `batt_warn` INT NOT NULL DEFAULT 40,
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`user_id`),
  CONSTRAINT `fk_user_settings_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
