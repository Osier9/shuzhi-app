package com.ressentinel.resource_sentinel

import android.app.AppOpsManager
import android.app.usage.NetworkStatsManager
import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.os.Build
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// S7 设备流量趋势：通过系统 [NetworkStatsManager] 读取本机移动数据用量。
///
/// 需要“使用情况访问”特殊权限（PACKAGE_USAGE_STATS），
/// 由 Dart 侧引导用户到系统设置页授权；未授权时查询抛 SecurityException，
/// Dart 侧捕获后回退为按套餐估算并标注“估算”。
class MainActivity : FlutterActivity() {

    private val channelName = "resource_sentinel/traffic_stats"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "hasUsageAccess" -> result.success(hasUsageAccess())
                        "openUsageAccessSettings" -> {
                            startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                            result.success(true)
                        }
                        "queryMobileTraffic" -> {
                            val startMs = call.argument<Number>("startMs")!!.toLong()
                            val endMs = call.argument<Number>("endMs")!!.toLong()
                            val bucketMs = call.argument<Number>("bucketMs")!!.toLong()
                            result.success(queryMobileTraffic(startMs, endMs, bucketMs))
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: SecurityException) {
                    // 未授予“使用情况访问”权限：交由 Dart 回退估算。
                    result.error("permission_denied", e.message, null)
                } catch (e: Exception) {
                    result.error("query_failed", e.message, null)
                }
            }
    }

    private fun hasUsageAccess(): Boolean {
        val ops = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ops.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName,
            )
        } else {
            @Suppress("DEPRECATION")
            ops.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName,
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    /// 按 [bucketMs] 步长逐桶查询本机移动数据用量（仅移动网络，不含 Wi-Fi）。
    ///
    /// 使用 networkType 重载（subscriberId 传 null，免 READ_PHONE_STATE）：
    /// NetworkTemplate 在部分编译 SDK 上不暴露公开 API。
    @Suppress("DEPRECATION")
    private fun queryMobileTraffic(
        startMs: Long,
        endMs: Long,
        bucketMs: Long,
    ): List<Map<String, Long>> {
        val nsm = getSystemService(Context.NETWORK_STATS_SERVICE) as NetworkStatsManager
        val buckets = mutableListOf<Map<String, Long>>()
        var cursor = startMs
        while (cursor < endMs) {
            val bucketEnd = minOf(cursor + bucketMs, endMs)
            val stats = nsm.querySummaryForDevice(
                ConnectivityManager.TYPE_MOBILE,
                null,
                cursor,
                bucketEnd,
            )
            buckets.add(
                mapOf(
                    "start" to cursor,
                    "end" to bucketEnd,
                    "bytes" to (stats.rxBytes + stats.txBytes),
                ),
            )
            cursor = bucketEnd
        }
        return buckets
    }
}
