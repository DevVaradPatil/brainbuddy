package com.example.brainbuddy

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.varaddev.brainbuddy/usage"

    // Package names of tracked "brain rot" apps
    private val trackedApps = setOf(
        "com.instagram.android",
        "com.google.android.youtube",
        "com.zhiliaoapp.musically",  // TikTok
        "com.snapchat.android",
        "com.facebook.katana",
        "com.twitter.android",
        "com.reddit.frontpage",
        "com.facebook.orca",
        "com.pinterest"
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "hasUsageStatsPermission" -> {
                        result.success(hasUsageStatsPermission())
                    }
                    "requestUsageStatsPermission" -> {
                        openUsageAccessSettings()
                        result.success(true)
                    }
                    "getTodayUsage" -> {
                        if (hasUsageStatsPermission()) {
                            result.success(getTodayTotalUsage())
                        } else {
                            result.error("PERMISSION_DENIED", "Usage stats permission not granted", null)
                        }
                    }
                    "getAppUsageDetails" -> {
                        if (hasUsageStatsPermission()) {
                            result.success(getAppUsageDetails())
                        } else {
                            result.error("PERMISSION_DENIED", "Usage stats permission not granted", null)
                        }
                    }
                    "getWeeklyUsage" -> {
                        if (hasUsageStatsPermission()) {
                            result.success(getWeeklyUsage())
                        } else {
                            result.error("PERMISSION_DENIED", "Usage stats permission not granted", null)
                        }
                    }
                    "getYesterdayUsage" -> {
                        if (hasUsageStatsPermission()) {
                            result.success(getYesterdayTotalUsage())
                        } else {
                            result.error("PERMISSION_DENIED", "Usage stats permission not granted", null)
                        }
                    }
                    else -> {
                        result.notImplemented()
                    }
                }
            } catch (e: Exception) {
                result.error("NATIVE_ERROR", "Unexpected error: ${e.message}", null)
            }
        }
    }

    private fun hasUsageStatsPermission(): Boolean {
        try {
            val appOps = getSystemService(Context.APP_OPS_SERVICE) as? AppOpsManager
            if (appOps == null) return false

            val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                appOps.unsafeCheckOpNoThrow(
                    AppOpsManager.OPSTR_GET_USAGE_STATS,
                    android.os.Process.myUid(),
                    packageName
                )
            } else {
                @Suppress("DEPRECATION")
                appOps.checkOpNoThrow(
                    AppOpsManager.OPSTR_GET_USAGE_STATS,
                    android.os.Process.myUid(),
                    packageName
                )
            }
            return mode == AppOpsManager.MODE_ALLOWED
        } catch (e: Exception) {
            return false
        }
    }

    private fun openUsageAccessSettings() {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
    }

    /**
     * Calculate app usage from UsageEvents - this is the accurate method used by Digital Wellbeing.
     * 
     * Uses ACTIVITY_RESUMED and ACTIVITY_PAUSED events to calculate exact foreground time.
     * This is more accurate than queryUsageStats() which uses pre-aggregated buckets.
     * 
     * @param startTime Start of time range (typically midnight for "today")
     * @param endTime End of time range (typically current time for "today")
     * @return Map of package name to usage time in milliseconds
     */
    private fun calculateUsageFromEvents(startTime: Long, endTime: Long): Map<String, Long> {
        val usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as? UsageStatsManager
            ?: return emptyMap()
        
        // 1. LOOKBACK: Query events starting 2 hours earlier to catch apps opened before 'startTime'
        // If an app was opened at 11:00 PM and 'startTime' is 12:00 AM, we need that 11:00 PM event.
        val lookbackTime = startTime - (2 * 60 * 60 * 1000) 
        val usageEvents = try {
            usageStatsManager.queryEvents(lookbackTime, endTime)
        } catch (e: Exception) {
            return emptyMap()
        }

        if (usageEvents == null) return emptyMap()

        val appUsageTimes = mutableMapOf<String, Long>()
        val appLastResumedTime = mutableMapOf<String, Long>()

        val event = UsageEvents.Event()

        try {
            while (usageEvents.hasNextEvent()) {
                usageEvents.getNextEvent(event)
                val packageName = event.packageName

                if (packageName == null || !trackedApps.contains(packageName)) continue

                when (event.eventType) {
                    UsageEvents.Event.ACTIVITY_RESUMED -> {
                        appLastResumedTime[packageName] = event.timeStamp
                    }
                    UsageEvents.Event.ACTIVITY_PAUSED, 
                    UsageEvents.Event.ACTIVITY_STOPPED -> { 
                        // Note: Check for STOPPED too, as some apps die without PAUSED
                        appLastResumedTime[packageName]?.let { resumedTime ->
                            // 2. CLAMP: Intersection of [resumedTime, event.timeStamp] and [startTime, endTime]
                            val sessionStart = maxOf(resumedTime, startTime)
                            val sessionEnd = minOf(event.timeStamp, endTime)
                            
                            if (sessionEnd > sessionStart) {
                                appUsageTimes[packageName] =
                                    appUsageTimes.getOrDefault(packageName, 0L) + (sessionEnd - sessionStart)
                            }
                        }
                        appLastResumedTime.remove(packageName)
                    }
                }
            }

            // Handle apps still in foreground right now
            val now = minOf(System.currentTimeMillis(), endTime)
            appLastResumedTime.forEach { (packageName, resumedTime) ->
                // 3. CLAMP CURRENT SESSION
                val sessionStart = maxOf(resumedTime, startTime)
                val sessionEnd = minOf(now, endTime)
                
                if (sessionEnd > sessionStart) {
                    appUsageTimes[packageName] =
                        appUsageTimes.getOrDefault(packageName, 0L) + (sessionEnd - sessionStart)
                }
            }
        } catch (e: Exception) {
            // Log error
        }

        return appUsageTimes
    }

    /**
     * Get today's start time (midnight) using proper day boundaries.
     * Uses Calendar to get the exact start of the current day in local timezone.
     */
    private fun getTodayStartTime(): Long {
        val calendar = Calendar.getInstance()
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        return calendar.timeInMillis
    }

    /**
     * Get today's total usage for all tracked apps.
     * Time range: midnight (00:00:00.000) to current time.
     */
    private fun getTodayTotalUsage(): Map<String, Any> {
        val startTime = getTodayStartTime()
        val endTime = System.currentTimeMillis()

        val usageMap = calculateUsageFromEvents(startTime, endTime)

        var totalTimeMillis: Long = 0
        val appsList = mutableListOf<String>()
        
        for ((pkg, time) in usageMap) {
            totalTimeMillis += time
            appsList.add(pkg)
        }

        val totalMinutes = (totalTimeMillis / 1000 / 60).toInt()
        val hours = totalMinutes / 60
        val minutes = totalMinutes % 60
        val formatted = if (hours > 0) "${hours}h ${minutes}m" else "${minutes}m"
        
        return mapOf(
            "totalTime" to totalMinutes,
            "totalTimeFormatted" to formatted,
            "apps" to appsList,
            "appsCount" to appsList.size
        )
    }

    /**
     * Get detailed per-app usage for today.
     * Returns list sorted by usage time (highest first).
     */
    private fun getAppUsageDetails(): List<Map<String, Any>> {
        val startTime = getTodayStartTime()
        val endTime = System.currentTimeMillis()

        val usageMap = calculateUsageFromEvents(startTime, endTime)
        val appUsageList = mutableListOf<Map<String, Any>>()
        
        for ((pkg, timeMillis) in usageMap) {
             val timeInMinutes = (timeMillis / 1000 / 60).toInt()
             if (timeInMinutes > 0) {
                 appUsageList.add(
                     mapOf(
                         "packageName" to pkg,
                         "time" to timeInMinutes
                     )
                 )
             }
        }

        return appUsageList.sortedByDescending { it["time"] as Int }
    }

    /**
     * Get usage data for the last 7 days (including today).
     * Each day uses proper day boundaries (midnight to midnight).
     * Today uses midnight to current time.
     */
    private fun getWeeklyUsage(): List<Map<String, Any>> {
        val weeklyData = mutableListOf<Map<String, Any>>()
        
        for (i in 6 downTo 0) {
            val dayCalendar = Calendar.getInstance()
            dayCalendar.add(Calendar.DAY_OF_YEAR, -i)
            
            // Set to start of day (midnight)
            dayCalendar.set(Calendar.HOUR_OF_DAY, 0)
            dayCalendar.set(Calendar.MINUTE, 0)
            dayCalendar.set(Calendar.SECOND, 0)
            dayCalendar.set(Calendar.MILLISECOND, 0)
            val startTime = dayCalendar.timeInMillis
            
            // Set to end of day
            dayCalendar.set(Calendar.HOUR_OF_DAY, 23)
            dayCalendar.set(Calendar.MINUTE, 59)
            dayCalendar.set(Calendar.SECOND, 59)
            dayCalendar.set(Calendar.MILLISECOND, 999)
            val endTime = dayCalendar.timeInMillis

            // For today (i==0), use current time as end time
            val queryEndTime = if (i == 0) System.currentTimeMillis() else endTime

            val usageMap = calculateUsageFromEvents(startTime, queryEndTime)

            var totalTimeMillis: Long = 0
            val appBreakdown = mutableListOf<Map<String, Any>>()
             
            for ((pkg, time) in usageMap) {
                totalTimeMillis += time
                val timeInMinutes = (time / 1000 / 60).toInt()
                if (timeInMinutes > 0) {
                    appBreakdown.add(mapOf("packageName" to pkg, "time" to timeInMinutes))
                }
            }

            // Format date as YYYY-MM-DD
            // Reset calendar to start of day for accurate date formatting
            dayCalendar.set(Calendar.HOUR_OF_DAY, 0)
            val year = dayCalendar.get(Calendar.YEAR)
            val month = dayCalendar.get(Calendar.MONTH) + 1
            val day = dayCalendar.get(Calendar.DAY_OF_MONTH)
            val dateString = String.format("%04d-%02d-%02d", year, month, day)
            
            // Get day of week abbreviation
            val dayOfWeek = when (dayCalendar.get(Calendar.DAY_OF_WEEK)) {
                Calendar.SUNDAY -> "Sun"
                Calendar.MONDAY -> "Mon"
                Calendar.TUESDAY -> "Tue"
                Calendar.WEDNESDAY -> "Wed"
                Calendar.THURSDAY -> "Thu"
                Calendar.FRIDAY -> "Fri"
                Calendar.SATURDAY -> "Sat"
                else -> "???"
            }

            weeklyData.add(
                mapOf(
                    "date" to dateString,
                    "dayOfWeek" to dayOfWeek,
                    "totalTime" to (totalTimeMillis / 1000 / 60).toInt(),
                    "apps" to appBreakdown.sortedByDescending { it["time"] as Int }
                )
            )
        }

        return weeklyData
    }

    /**
     * Get yesterday's total usage in minutes.
     * Used for streak calculation.
     */
    private fun getYesterdayTotalUsage(): Int {
        val calendar = Calendar.getInstance()
        calendar.add(Calendar.DAY_OF_YEAR, -1)
        
        // Set to start of yesterday (midnight)
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        val startTime = calendar.timeInMillis
        
        // Set to end of yesterday (23:59:59.999)
        calendar.set(Calendar.HOUR_OF_DAY, 23)
        calendar.set(Calendar.MINUTE, 59)
        calendar.set(Calendar.SECOND, 59)
        calendar.set(Calendar.MILLISECOND, 999)
        val endTime = calendar.timeInMillis

        val usageMap = calculateUsageFromEvents(startTime, endTime)

        var totalTimeMillis: Long = 0
        for ((_, time) in usageMap) {
            totalTimeMillis += time
        }

        return (totalTimeMillis / 1000 / 60).toInt()
    }
}
