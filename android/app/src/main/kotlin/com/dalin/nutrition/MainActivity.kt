package com.dalin.nutrition

import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.PermissionController
import androidx.health.connect.client.aggregate.AggregateMetric
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.ActiveCaloriesBurnedRecord
import androidx.health.connect.client.records.DistanceRecord
import androidx.health.connect.client.records.SleepSessionRecord
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.records.WeightRecord
import androidx.health.connect.client.request.AggregateRequest
import androidx.health.connect.client.request.ReadRecordsRequest
import androidx.health.connect.client.time.TimeRangeFilter
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.time.Instant
import kotlin.math.roundToInt
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val HEALTH_CHANNEL = "com.dalin.nutrition/health_connect"
        private const val HEALTH_CONNECT_PACKAGE = "com.google.android.apps.healthdata"
        private const val SAMSUNG_HEALTH_PACKAGE = "com.sec.android.app.shealth"
        private const val GOOGLE_FIT_PACKAGE = "com.google.android.apps.fitness"
        private const val ACTION_MANAGE_HEALTH_PERMISSIONS =
            "android.health.connect.action.MANAGE_HEALTH_PERMISSIONS"
    }

    private val stepsPermission = HealthPermission.getReadPermission(StepsRecord::class)
    private val distancePermission = HealthPermission.getReadPermission(DistanceRecord::class)
    private val caloriesPermission =
        HealthPermission.getReadPermission(ActiveCaloriesBurnedRecord::class)
    private val sleepPermission = HealthPermission.getReadPermission(SleepSessionRecord::class)
    private val weightPermission = HealthPermission.getReadPermission(WeightRecord::class)

    private val requiredPermissions = setOf(
        stepsPermission,
        distancePermission,
        caloriesPermission,
        sleepPermission,
        weightPermission,
    )

    private val healthScope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private var pendingPermissionResult: MethodChannel.Result? = null

    // Must be registered before Activity reaches STARTED state.
    private val requestHealthPermissionsLauncher =
        registerForActivityResult(
            PermissionController.createRequestPermissionResultContract(),
        ) { granted: Set<String> ->
            val callback = pendingPermissionResult
            pendingPermissionResult = null
            val anyUseful = granted.contains(stepsPermission) ||
                granted.contains(sleepPermission) ||
                granted.contains(weightPermission)
            callback?.success(
                mapOf(
                    "granted" to anyUseful,
                    "allGranted" to granted.containsAll(requiredPermissions),
                    "hasDistance" to granted.contains(distancePermission),
                    "hasCalories" to granted.contains(caloriesPermission),
                    "hasSleep" to granted.contains(sleepPermission),
                    "hasWeight" to granted.contains(weightPermission),
                ),
            )
        }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, HEALTH_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getStatus" -> handleGetStatus(result)
                    "requestPermissions" -> handleRequestPermissions(result)
                    "readDailySummary" -> {
                        val startMs = call.argument<Number>("startEpochMillis")?.toLong()
                        val endMs = call.argument<Number>("endEpochMillis")?.toLong()
                        if (startMs == null || endMs == null || endMs <= startMs) {
                            result.error(
                                "INVALID_ARGS",
                                "startEpochMillis and endEpochMillis are required",
                                null,
                            )
                        } else {
                            handleReadDailySummary(startMs, endMs, result)
                        }
                    }
                    "readSleepAndWeight" -> {
                        val sleepStartMs = call.argument<Number>("sleepStartMillis")?.toLong()
                        val sleepEndMs = call.argument<Number>("sleepEndMillis")?.toLong()
                        val weightStartMs = call.argument<Number>("weightStartMillis")?.toLong()
                        val weightEndMs = call.argument<Number>("weightEndMillis")?.toLong()
                        if (sleepStartMs == null || sleepEndMs == null ||
                            weightStartMs == null || weightEndMs == null
                        ) {
                            result.error(
                                "INVALID_ARGS",
                                "sleep and weight time range millis are required",
                                null,
                            )
                        } else {
                            handleReadSleepAndWeight(
                                sleepStartMs,
                                sleepEndMs,
                                weightStartMs,
                                weightEndMs,
                                result,
                            )
                        }
                    }
                    "openSettings" -> {
                        val opened = openHealthConnectSettings()
                        result.success(opened)
                    }
                    "installHealthConnect" -> {
                        val opened = openHealthConnectInstall()
                        result.success(opened)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.dalin.nutrition/app_utils")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openUrl" -> {
                        val rawUrl = call.argument<String>("url")?.trim().orEmpty()
                        if (rawUrl.startsWith("https://") || rawUrl.startsWith("http://")) {
                            try {
                                val intent = Intent(Intent.ACTION_VIEW, Uri.parse(rawUrl)).apply {
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                startActivity(intent)
                                result.success(true)
                            } catch (_: Exception) {
                                result.success(false)
                            }
                        } else {
                            result.success(false)
                        }
                    }
                    "getAppVersion" -> {
                        try {
                            val pkg = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                                packageManager.getPackageInfo(
                                    packageName,
                                    PackageManager.PackageInfoFlags.of(0),
                                )
                            } else {
                                @Suppress("DEPRECATION")
                                packageManager.getPackageInfo(packageName, 0)
                            }
                            val code = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                                pkg.longVersionCode
                            } else {
                                @Suppress("DEPRECATION")
                                pkg.versionCode.toLong()
                            }
                            result.success(
                                mapOf(
                                    "versionName" to (pkg.versionName ?: "1.0.0"),
                                    "buildNumber" to code.toInt(),
                                ),
                            )
                        } catch (_: Exception) {
                            result.success(
                                mapOf("versionName" to "1.0.0", "buildNumber" to 1),
                            )
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        healthScope.cancel()
        super.onDestroy()
    }

    private fun isPackageInstalled(packageName: String): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getPackageInfo(
                    packageName,
                    PackageManager.PackageInfoFlags.of(0),
                )
            } else {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(packageName, 0)
            }
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        } catch (_: Exception) {
            false
        }
    }

    private fun detectInstalledFitnessApps(): List<String> {
        val sources = mutableListOf<String>()
        if (isPackageInstalled(SAMSUNG_HEALTH_PACKAGE)) {
            sources.add("samsung_health")
        }
        if (isPackageInstalled(GOOGLE_FIT_PACKAGE)) {
            sources.add("google_fit")
        }
        return sources
    }

    private fun handleGetStatus(result: MethodChannel.Result) {
        val sdkStatus = try {
            HealthConnectClient.getSdkStatus(this)
        } catch (_: Exception) {
            HealthConnectClient.SDK_UNAVAILABLE
        }

        val installedApps = detectInstalledFitnessApps()

        if (sdkStatus != HealthConnectClient.SDK_AVAILABLE) {
            val statusStr = when (sdkStatus) {
                HealthConnectClient.SDK_UNAVAILABLE_PROVIDER_UPDATE_REQUIRED -> "update_required"
                else -> "unavailable"
            }
            result.success(
                mapOf(
                    "status" to statusStr,
                    "hasPermissions" to false,
                    "hasDistance" to false,
                    "hasCalories" to false,
                    "installedApps" to installedApps,
                ),
            )
            return
        }

        healthScope.launch {
            try {
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                val granted = withContext(Dispatchers.IO) {
                    client.permissionController.getGrantedPermissions()
                }
                result.success(
                    mapOf(
                        "status" to "available",
                        "hasPermissions" to (granted.contains(stepsPermission) ||
                            granted.contains(sleepPermission) ||
                            granted.contains(weightPermission)),
                        "allGranted" to granted.containsAll(requiredPermissions),
                        "hasDistance" to granted.contains(distancePermission),
                        "hasCalories" to granted.contains(caloriesPermission),
                        "hasSleep" to granted.contains(sleepPermission),
                        "hasWeight" to granted.contains(weightPermission),
                        "installedApps" to installedApps,
                    ),
                )
            } catch (e: Exception) {
                result.success(
                    mapOf(
                        "status" to "available",
                        "hasPermissions" to false,
                        "allGranted" to false,
                        "hasDistance" to false,
                        "hasCalories" to false,
                        "hasSleep" to false,
                        "hasWeight" to false,
                        "installedApps" to installedApps,
                        "error" to (e.message ?: "unknown"),
                    ),
                )
            }
        }
    }

    private fun handleRequestPermissions(result: MethodChannel.Result) {
        val sdkStatus = try {
            HealthConnectClient.getSdkStatus(this)
        } catch (_: Exception) {
            HealthConnectClient.SDK_UNAVAILABLE
        }

        if (sdkStatus != HealthConnectClient.SDK_AVAILABLE) {
            result.success(
                mapOf(
                    "granted" to false,
                    "status" to if (sdkStatus == HealthConnectClient.SDK_UNAVAILABLE_PROVIDER_UPDATE_REQUIRED) {
                        "update_required"
                    } else {
                        "unavailable"
                    },
                ),
            )
            return
        }

        healthScope.launch {
            try {
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                val granted = withContext(Dispatchers.IO) {
                    client.permissionController.getGrantedPermissions()
                }
                if (granted.containsAll(requiredPermissions)) {
                    result.success(
                        mapOf(
                            "granted" to true,
                            "allGranted" to true,
                            "hasDistance" to true,
                            "hasCalories" to true,
                            "hasSleep" to true,
                            "hasWeight" to true,
                        ),
                    )
                    return@launch
                }

                // Clear any stale callback before launching the permission dialog.
                pendingPermissionResult?.success(
                    mapOf("granted" to false, "cancelled" to true),
                )
                pendingPermissionResult = result
                requestHealthPermissionsLauncher.launch(requiredPermissions)
            } catch (e: Exception) {
                pendingPermissionResult = null
                result.error("PERMISSION_ERROR", e.message, null)
            }
        }
    }

    private fun handleReadDailySummary(
        startMs: Long,
        endMs: Long,
        result: MethodChannel.Result,
    ) {
        val sdkStatus = try {
            HealthConnectClient.getSdkStatus(this)
        } catch (_: Exception) {
            HealthConnectClient.SDK_UNAVAILABLE
        }

        if (sdkStatus != HealthConnectClient.SDK_AVAILABLE) {
            result.success(
                mapOf(
                    "synced" to false,
                    "reason" to if (sdkStatus == HealthConnectClient.SDK_UNAVAILABLE_PROVIDER_UPDATE_REQUIRED) {
                        "update_required"
                    } else {
                        "unavailable"
                    },
                ),
            )
            return
        }

        healthScope.launch {
            try {
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                val granted = withContext(Dispatchers.IO) {
                    client.permissionController.getGrantedPermissions()
                }

                val metrics = mutableSetOf<AggregateMetric<*>>()
                if (granted.contains(stepsPermission)) {
                    metrics.add(StepsRecord.COUNT_TOTAL)
                }
                if (granted.contains(distancePermission)) {
                    metrics.add(DistanceRecord.DISTANCE_TOTAL)
                }
                if (granted.contains(caloriesPermission)) {
                    metrics.add(ActiveCaloriesBurnedRecord.ACTIVE_CALORIES_TOTAL)
                }

                if (metrics.isEmpty()) {
                    result.success(
                        mapOf(
                            "synced" to false,
                            "reason" to "permission_required",
                        ),
                    )
                    return@launch
                }

                val response = withContext(Dispatchers.IO) {
                    client.aggregate(
                        AggregateRequest(
                            metrics = metrics,
                            timeRangeFilter = TimeRangeFilter.between(
                                Instant.ofEpochMilli(startMs),
                                Instant.ofEpochMilli(endMs),
                            ),
                        ),
                    )
                }

                val totalSteps = (response[StepsRecord.COUNT_TOTAL] ?: 0L).toInt()
                val distanceMeters = response[DistanceRecord.DISTANCE_TOTAL]?.inMeters
                val distanceKm = if (distanceMeters != null && distanceMeters > 0.0) {
                    distanceMeters / 1000.0
                } else {
                    null
                }
                val activeKcalRaw =
                    response[ActiveCaloriesBurnedRecord.ACTIVE_CALORIES_TOTAL]?.inKilocalories
                val activeCalories = if (activeKcalRaw != null && activeKcalRaw > 0.0) {
                    activeKcalRaw.roundToInt()
                } else {
                    null
                }

                val originPackages = response.dataOrigins.map { it.packageName }.distinct()
                val source = resolveFriendlySource(originPackages)

                result.success(
                    mapOf(
                        "synced" to true,
                        "steps" to totalSteps,
                        "distanceKm" to distanceKm,
                        "activeCalories" to activeCalories,
                        "source" to source,
                        "originPackages" to originPackages,
                    ),
                )
            } catch (e: SecurityException) {
                result.success(
                    mapOf(
                        "synced" to false,
                        "reason" to "permission_required",
                    ),
                )
            } catch (e: Exception) {
                result.error("READ_ERROR", e.message, null)
            }
        }
    }

    private fun handleReadSleepAndWeight(
        sleepStartMs: Long,
        sleepEndMs: Long,
        weightStartMs: Long,
        weightEndMs: Long,
        result: MethodChannel.Result,
    ) {
        val sdkStatus = try {
            HealthConnectClient.getSdkStatus(this)
        } catch (_: Exception) {
            HealthConnectClient.SDK_UNAVAILABLE
        }

        if (sdkStatus != HealthConnectClient.SDK_AVAILABLE) {
            result.success(
                mapOf(
                    "synced" to false,
                    "reason" to if (sdkStatus == HealthConnectClient.SDK_UNAVAILABLE_PROVIDER_UPDATE_REQUIRED) {
                        "update_required"
                    } else {
                        "unavailable"
                    },
                ),
            )
            return
        }

        healthScope.launch {
            try {
                val client = HealthConnectClient.getOrCreate(this@MainActivity)
                val granted = withContext(Dispatchers.IO) {
                    client.permissionController.getGrantedPermissions()
                }
                val canReadSleep = granted.contains(sleepPermission)
                val canReadWeight = granted.contains(weightPermission)
                if (!canReadSleep && !canReadWeight) {
                    result.success(
                        mapOf(
                            "synced" to false,
                            "reason" to "permission_required",
                        ),
                    )
                    return@launch
                }

                val origins = mutableSetOf<String>()
                var sleepMinutes: Int? = null
                if (canReadSleep && sleepEndMs > sleepStartMs) {
                    val sleepAgg = withContext(Dispatchers.IO) {
                        client.aggregate(
                            AggregateRequest(
                                metrics = setOf(SleepSessionRecord.SLEEP_DURATION_TOTAL),
                                timeRangeFilter = TimeRangeFilter.between(
                                    Instant.ofEpochMilli(sleepStartMs),
                                    Instant.ofEpochMilli(sleepEndMs),
                                ),
                            ),
                        )
                    }
                    val duration = sleepAgg[SleepSessionRecord.SLEEP_DURATION_TOTAL]
                    if (duration != null && duration.toMinutes() > 0L) {
                        sleepMinutes = duration.toMinutes().toInt()
                    }
                    sleepAgg.dataOrigins.forEach { origins.add(it.packageName) }
                }

                var weightKg: Double? = null
                var weightEpochMillis: Long? = null
                if (canReadWeight && weightEndMs > weightStartMs) {
                    val weightResp = withContext(Dispatchers.IO) {
                        client.readRecords(
                            ReadRecordsRequest(
                                recordType = WeightRecord::class,
                                timeRangeFilter = TimeRangeFilter.between(
                                    Instant.ofEpochMilli(weightStartMs),
                                    Instant.ofEpochMilli(weightEndMs),
                                ),
                            ),
                        )
                    }
                    val latest = weightResp.records.maxByOrNull { it.time }
                    if (latest != null && latest.weight.inKilograms > 0.0) {
                        weightKg = latest.weight.inKilograms
                        weightEpochMillis = latest.time.toEpochMilli()
                        origins.add(latest.metadata.dataOrigin.packageName)
                    }
                }

                result.success(
                    mapOf(
                        "synced" to true,
                        "sleepMinutes" to sleepMinutes,
                        "weightKg" to weightKg,
                        "weightEpochMillis" to weightEpochMillis,
                        "source" to resolveFriendlySource(origins.toList()),
                    ),
                )
            } catch (e: SecurityException) {
                result.success(
                    mapOf(
                        "synced" to false,
                        "reason" to "permission_required",
                    ),
                )
            } catch (e: Exception) {
                result.error("READ_ERROR", e.message, null)
            }
        }
    }

    private fun resolveFriendlySource(packages: List<String>): String? {
        if (packages.isEmpty()) return null
        val hasSamsung = packages.any {
            it == SAMSUNG_HEALTH_PACKAGE || it.contains("shealth", ignoreCase = true) ||
                it.contains("samsung", ignoreCase = true)
        }
        val hasGoogleFit = packages.any {
            it == GOOGLE_FIT_PACKAGE || it.contains("fitness", ignoreCase = true)
        }
        return when {
            hasSamsung && hasGoogleFit -> "samsung_and_fit"
            hasSamsung -> "samsung_health"
            hasGoogleFit -> "google_fit"
            else -> "health_connect"
        }
    }

    private fun openHealthConnectSettings(): Boolean {
        return try {
            val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                Intent(ACTION_MANAGE_HEALTH_PERMISSIONS).apply {
                    putExtra(Intent.EXTRA_PACKAGE_NAME, packageName)
                }
            } else {
                Intent(HealthConnectClient.ACTION_HEALTH_CONNECT_SETTINGS)
            }
            startActivity(intent)
            true
        } catch (_: Exception) {
            try {
                startActivity(Intent(HealthConnectClient.ACTION_HEALTH_CONNECT_SETTINGS))
                true
            } catch (_: Exception) {
                false
            }
        }
    }

    private fun openHealthConnectInstall(): Boolean {
        return try {
            val uri = Uri.parse(
                "market://details?id=$HEALTH_CONNECT_PACKAGE&url=healthconnect%3A%2F%2Fonboarding",
            )
            val intent = Intent(Intent.ACTION_VIEW, uri).apply {
                setPackage("com.android.vending")
                putExtra("overlay", true)
                putExtra("callerId", packageName)
            }
            startActivity(intent)
            true
        } catch (_: Exception) {
            try {
                val webUri = Uri.parse(
                    "https://play.google.com/store/apps/details?id=$HEALTH_CONNECT_PACKAGE",
                )
                startActivity(Intent(Intent.ACTION_VIEW, webUri))
                true
            } catch (_: Exception) {
                false
            }
        }
    }
}
