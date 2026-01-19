# Flutter Project Generation Prompt - BrainBuddy Migration

Use this comprehensive prompt to generate a complete Flutter version of BrainBuddy in one go. This prompt includes every detail, feature, and specification from the React Native Expo version.

---

## 🎯 MASTER PROMPT FOR FLUTTER BRAINBUDDY

Create a complete Flutter application called **BrainBuddy** - a digital wellness companion that tracks and manages social media app usage ("brain rot" apps) with real-time brain health visualization, intelligent notifications, streak tracking, and comprehensive analytics.

### 📱 **PLATFORM TARGETS**
- **Primary**: Android (with full native usage tracking)
- **Minimum SDK**: Android API 21+ (Android 5.0)
- **Architecture**: Clean Architecture with BLoC/Riverpod state management

---

## 🎨 **APP STRUCTURE & NAVIGATION**

### **1. Navigation Flow**

**Root Navigator (Material/Cupertino)**:
```
LoginScreen (initial route)
  ↓
MainScaffold (Bottom Navigation)
  ├── Home Tab
  ├── Usage Tab  
  └── Settings Tab
```

**Bottom Navigation Bar**:
- 3 tabs with icons (Material Icons)
- Active color: Indigo (#6366f1)
- Inactive color: Gray (#9ca3af)
- Labels: "Home", "Usage", "Settings"
- Icons: home, analytics, settings (with outline variants)

---

## 🔐 **SCREEN 1: LOGIN/ONBOARDING**

### **Design Requirements**
- Full-screen centered layout
- White background
- Brain animation at top (use Lottie or Rive)
- App title: "BrainBuddy" (32sp, bold)
- Subtitle: "Your Digital Wellness Companion" (16sp, gray)
- Description: "Track and manage your digital habits with real-time insights"
- Name input field with label "What should we call you?"
- "Get Started" button (disabled when empty)
- Keyboard avoiding behavior

### **Functionality**
```dart
- Store username in SharedPreferences/Hive
- Check for existing user on app launch
- Auto-navigate to main app if user exists
- On first login → show permissions modal after navigation
- Clear permissions flag on new login
- Validation: Name required, max 30 characters, trim whitespace
```

### **State Management**
- Loading state during save
- Form validation
- Auto-check for existing user in initState

---

## 🧠 **SCREEN 2: HOME DASHBOARD**

### **Layout Structure** (Top to Bottom)

**1. App Bar**
- Title: "BrainBuddy"
- Refresh icon button (triggers manual refresh)
- Clean, minimal design

**2. Brain Visualization Section**
- Large animated brain in center (300x300dp)
- 5 different animation states based on usage percentage
- Smooth transitions between states
- Dismissible brain health message tooltip below

**3. Usage Statistics Card**
- Large circular progress indicator
- Current usage vs daily limit
- Percentage display in center
- Color-coded: Green (0-50%), Yellow (50-75%), Orange (75-90%), Red (90%+)
- Time formatted: "2h 30m" style
- "X% of your daily limit used"

**4. Streak Display Card**
- 🔥 emoji + current streak counter
- "X day streak" text
- Trophy emoji + best streak
- Gradient background for positive streaks
- Celebration animations on milestones

**5. Top Apps Section**
- Title: "Today's Top Apps"
- Top 3 most-used apps shown
- Each app card shows:
  - App icon (Material Icon mapped to package name)
  - App name
  - Usage time
  - Brand color accent (Instagram: pink, YouTube: red, etc.)
- Horizontal scrollable if needed
- Empty state: "No tracked apps used today"

### **Dynamic Brain Visualization States**

Implement 5 health states with animations:

**HEALTHY (0-25% usage)**:
```dart
- Color: Bright blue/green gradient
- Pulsing animation (scale 1.0 to 1.05)
- Floating particle effects (8 particles)
- Orbital ring animations (3 rings)
- Sparkle effects (4 layers)
- Animation speed: 1.0x
- Glow intensity: Maximum
```

**TIRED (25-50% usage)**:
```dart
- Color: Light blue with yellow tints
- Slower pulse (scale 1.0 to 1.03)
- Reduced particles (6 particles)
- 2 orbital rings
- 2 sparkle layers
- Animation speed: 0.8x
- Glow intensity: Medium-high
```

**STRAINED (50-75% usage)**:
```dart
- Color: Orange/yellow gradient
- Minimal pulse
- 4 particles
- 1 orbital ring
- No sparkles
- Animation speed: 0.6x
- Glow intensity: Medium
- Warning indicators appear
```

**DAMAGED (75-100% usage)**:
```dart
- Color: Red/orange with dark tints
- No pulse, slight shake/wobble
- 2 particles
- No orbital rings
- Smoke effects (3 layers) start appearing
- Animation speed: 0.4x
- Glow intensity: Low
- Damage indicators visible
```

**CRITICAL (100%+ usage)**:
```dart
- Color: Dark red with black smoke
- Erratic shake/glitch effect
- No positive particles
- Heavy smoke effects (all 3 layers)
- Animation speed: 0.2x
- Glow: Pulsing red warning
- Maximum damage indicators
- Urgent visual state
```

**Animation Implementation**:
- Use Lottie (lottie-flutter package) or custom Canvas animations
- Smooth state transitions with interpolation
- Particle system using CustomPaint or animation controllers
- 60 FPS target for smooth experience

### **Brain Health Messages**

Dismissible tooltip/card below brain:
```dart
HEALTHY: "Your brain feels amazing! Keep this glow alive 🌱"
TIRED: "Your brain is yawning 😪 Maybe take a mindful break?"
STRAINED: "Brain strain alert 🚨 How about a quick walk?"
DAMAGED: "Overuse detected! Your brain is overheating 🔥"
CRITICAL: "CRITICAL 🚨 Your brain is in meltdown mode!"
```

### **Functionality**

```dart
- Pull-to-refresh to reload all data
- Auto-refresh on app resume from background
- Check usage permission status continuously
- Load settings (daily limit) from storage
- Load streak data
- Fetch today's usage from native module
- Fetch per-app usage details
- Calculate health percentage: 100 - ((usage / limit) * 100)
- Update streak based on usage vs limit
- Send intelligent notifications at milestones
- Show permission request if not granted
- Loading states during data fetch
- Error handling with retry options
```

### **State Requirements**
- Usage data (total time, apps, count)
- Daily limit (from settings)
- Current streak, best streak
- Permission status
- Loading/refreshing states
- App usage details list
- Brain health percentage

### **Performance**
- Debounced refresh (prevent multiple simultaneous calls)
- Cached data with timestamp
- Efficient list rendering for top apps
- Optimized animation frame rates

---

## 📊 **SCREEN 3: USAGE ANALYTICS**

### **Layout Structure**

**1. Today's Statistics Card**
```dart
- Elevated card with gradient background
- Icon: Today's date or calendar icon
- Total time used: "2h 30m"
- Number of apps used: "5 apps"
- Top app with icon and name
- Comparison with yesterday: "↑ 20% vs yesterday" (green/red)
```

**2. Weekly Bar Chart**
```dart
- Package: fl_chart or syncfusion_flutter_charts
- 7 bars representing last 7 days
- X-axis: Mon, Tue, Wed, Thu, Fri, Sat, Sun
- Y-axis: Usage time in minutes/hours
- Color gradient based on usage level:
  - Green: 0-50% of average
  - Yellow: 50-75%
  - Orange: 75-100%
  - Red: 100%+
- Interactive: Tap to show exact value
- Smooth animations when data updates
```

**3. Weekly Statistics Card**
```dart
- 7-day average usage
- Weekly most-used app with icon
- Total weekly time
- Trend indicator: "↓ 15% vs last week"
```

**4. App Usage Breakdown** (Optional Expandable Section)
```dart
- List of all tracked apps used this week
- Each item: App icon, name, total weekly time, percentage
- Sorted by usage time descending
```

### **Functionality**

```dart
- Load today's total usage from native module
- Fetch weekly data (last 7 days) from native module
- Calculate weekly most-used app across all days
- Calculate 7-day average
- Calculate yesterday's usage for comparison
- Pull-to-refresh
- Empty state: "No data yet - start using tracked apps"
- Permission handling: Show request if not granted
- Auto-refresh on app resume
- Loading skeleton for chart during fetch
```

### **Data Processing**

```dart
// Weekly data structure
List<DailyUsage> weeklyData = [
  DailyUsage(
    date: DateTime,
    totalMinutes: int,
    topApps: List<AppUsage>,
  ),
];

// Calculate weekly most-used app
Map<String, int> appTotals = {};
for each day in weeklyData:
  for each app in day.topApps:
    appTotals[app.packageName] += app.timeInMinutes;
mostUsedApp = max(appTotals);
```

---

## ⚙️ **SCREEN 4: SETTINGS**

### **Layout Structure** (Scrollable)

**1. Daily Limit Section**
```dart
Card(
  title: "Daily Usage Limit",
  subtitle: "Currently: 2h 0m",
  trailing: Edit icon,
  onTap: Show time picker modal
)
```

**Time Picker Modal**:
```dart
- Modal bottom sheet or dialog
- Hours slider: 0-12 hours (step: 1)
- Minutes slider: 0-55 minutes (step: 5)
- Preview: "Daily limit: 2h 30m"
- Save button (saves to storage)
- Cancel button
- Visual feedback on save (snackbar/toast)
```

**2. Permissions Section**

**Usage Access Card** (Android only):
```dart
Card(
  icon: Shield icon,
  title: "Usage Access Permission",
  subtitle: "Required to track app usage",
  status: Granted/Not Granted (with color indicator),
  buttons: [
    "Grant Access" → Opens Android usage access settings,
    "Refresh Status" → Re-checks permission
  ]
)
```

**Notification Permission Card**:
```dart
Card(
  icon: Notification icon,
  title: "Notifications",
  subtitle: "Get mindful reminders",
  trailing: Switch toggle,
  onChanged: Save to storage
)
```

**3. Streak Management**

**Streak Statistics Card**:
```dart
Expandable card showing:
- Current streak: X days 🔥
- Best streak: Y days 🏆
- Total streaks earned: Z
- Average streak length: W days
- Streak history list (scrollable):
  - Each entry: "7 days - Dec 1-7, 2025"
  - Icon: 🔥 or ⭐
```

**Reset Streak Button**:
```dart
- Dangerous action button (red)
- Confirmation dialog:
  - Title: "Reset Streak?"
  - Message: "This will reset your current streak to 0. Are you sure?"
  - Cancel / Confirm buttons
- Toast message on success
```

**4. About Section**
```dart
- App version
- Package name
- Developer info (optional)
- Links: Privacy policy, terms of service (optional)
```

**5. Advanced Section** (Optional, expandable)
```dart
- Background Service Status:
  - Indicator: Running/Stopped
  - Last check time
  - Test button to trigger manual check
- Test Notifications button
- Reset to Defaults button:
  - Confirmation dialog
  - Resets limit to 2 hours, notifications on
  - Toast feedback
- Clear data (with confirmation)
```

### **Functionality**

```dart
- Load all settings from storage on init
- Save settings immediately on change
- Request permissions with proper platform checks
- Android: Intent to ACTION_USAGE_ACCESS_SETTINGS
- iOS: Show message that usage tracking unavailable
- Refresh permission status on app resume
- Load and display streak statistics
- Reset streak with confirmation
- Export settings logic for potential cloud sync
```

---

## 🔔 **NOTIFICATION SYSTEM**

### **Notification Channels (Android)**

**1. Usage Milestones Channel**
```dart
- ID: 'brainbuddy-milestones'
- Name: 'Usage Milestones'
- Importance: HIGH
- Sound: Default
- Vibration: [0, 250, 250, 250]
- Color: #6366f1 (Indigo)
```

**2. Brain Health Alerts Channel**
```dart
- ID: 'brainbuddy-health'
- Name: 'Brain Health Alerts'
- Importance: MAX
- Sound: Default
- Vibration: [0, 500, 250, 500]
- Color: #ef4444 (Red)
```

**3. Streak Updates Channel**
```dart
- ID: 'brainbuddy-streaks'
- Name: 'Streak Updates'
- Importance: DEFAULT
- Sound: Default
- Vibration: [0, 250, 250, 250]
- Color: #10b981 (Green)
```

**4. Daily Motivation Channel**
```dart
- ID: 'brainbuddy-motivation'
- Name: 'Daily Motivation'
- Importance: LOW
- Sound: Default
- Vibration: [0, 250]
- Color: #8b5cf6 (Purple)
```

### **Smart Notification Messages**

Based on usage percentage and brain health state:

**HEALTHY (0-25%)**:
```dart
Title: "🧠✨ Brain Status: Thriving"
Messages (random selection):
- "Your brain feels amazing! {usage}/{limit} minutes used. Keep this glow alive 🌱"
- "Neurons are smiling! Only {usage}/{limit} minutes — balance looks perfect 💚"
- "Your focus is strong — {usage}/{limit} minutes. BrainBuddy is proud of you 🥳"
- "Balanced living: {usage}/{limit} minutes. Your brain is literally shining! 🌟"
```

**TIRED (25-50%)**:
```dart
Title: "🧠😴 Brain Status: Getting Sleepy"
Messages:
- "Your brain is yawning 😪 {usage}/{limit} minutes — maybe stretch or hydrate?"
- "Neurons are slowing down. {usage}/{limit} minutes in — take a mindful break ✨"
- "At {usage}/{limit} minutes… your brain buddy whispers: 'Let's rest a little?' 🌙"
- "Energy dip at {usage}/{limit} minutes — give your mind a breather 💆"
```

**STRAINED (50-75%)**:
```dart
Title: "🧠⚠️ Brain Status: Under Strain"
Messages:
- "Brain strain alert 🚨 {usage}/{limit} minutes — how about a quick walk?"
- "Too much scrolling 😵 {usage}/{limit} minutes — your neurons need fresh air!"
- "At {usage}/{limit} minutes, your brain feels overloaded ⚡ recharge offline?"
- "Warning: {usage}/{limit} minutes in… your mental battery is running low 🔋"
```

**DAMAGED (75-100%)**:
```dart
Title: "🧠💔 Brain Status: Overloaded"
Messages:
- "Overuse detected! {usage}/{limit} minutes — your brain is overheating 🔥"
- "Ouch… {usage}/{limit} minutes of nonstop input. Give your neurons relief 🛑"
- "Damage risk ⚡ {usage}/{limit} minutes — step back before burnout sets in."
- "Your brain buddy is hurting 😢 {usage}/{limit} minutes — let's detox a bit."
```

**CRITICAL (100%+)**:
```dart
Title: "🧠💀 Brain Status: Critical"
Messages:
- "CRITICAL 🚨 {usage}/{limit} minutes! Your brain is in meltdown mode!"
- "Emergency! {usage}/{limit} minutes — neurons are shutting down 💥"
- "BrainBuddy is begging 🧠🙏 {usage}/{limit} minutes is too much to handle!"
- "Digital overdose ⚡ {usage}/{limit} minutes — save your brain before collapse!"
```

### **Notification Timing & Logic**

**Usage Milestone Notifications**:
```dart
Trigger at: 50%, 75%, 90%, 100%, 110% of daily limit
Frequency: Once per milestone per day
Channel: Usage Milestones
Include: Current usage, percentage, brain state
```

**Streak Notifications**:
```dart
- Streak achievement: 7, 14, 21, 30, 60, 90, 180, 365 days
- New best streak reached
- Streak at risk warning (near end of day, still possible to save)
- Streak broken alert
Channel: Streak Updates
```

**Daily Motivation**:
```dart
- Scheduled daily at 9:00 AM
- Motivational quote or tip
- Repeating notification
Channel: Daily Motivation
```

**Anti-Spam System**:
```dart
- 30-second cooldown between same notification types
- Mutex lock to prevent race conditions
- Check last notification timestamp
- Deduplicate identical messages
- Queue system for multiple triggers
```

### **Implementation Requirements**

**Packages**:
- `flutter_local_notifications` for Android/iOS
- `workmanager` for background tasks
- `timezone` for scheduled notifications

**Features**:
```dart
- Initialize notification service on app start
- Request permissions (Android 13+ explicit request)
- Create all channels on Android
- Handle notification tap actions
- Background notification processing
- Notification action buttons (dismiss, open app, snooze)
```

---

## 🎯 **STREAK SYSTEM**

### **Streak Logic**

```dart
class StreakManager {
  // Success criteria: Daily usage <= daily limit
  
  Future<int> updateStreak(int todayUsage, int dailyLimit) async {
    String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    String? lastCheck = await storage.read('lastStreakCheck');
    
    // Don't update multiple times per day
    if (lastCheck == today) {
      return await getCurrentStreak();
    }
    
    int currentStreak = await getCurrentStreak();
    bool metLimit = todayUsage <= dailyLimit;
    
    // Check for missed days
    DateTime? lastCheckDate = lastCheck != null ? DateTime.parse(lastCheck) : null;
    DateTime yesterday = DateTime.now().subtract(Duration(days: 1));
    String yesterdayString = DateFormat('yyyy-MM-dd').format(yesterday);
    
    int newStreak;
    
    if (metLimit) {
      // Met limit today
      if (lastCheckDate != null && lastCheck != yesterdayString && currentStreak > 0) {
        // Missed days - reset and save history
        await saveStreakToHistory(currentStreak, lastCheck!, today);
        newStreak = 1; // Start new streak
      } else {
        newStreak = currentStreak + 1;
      }
    } else {
      // Failed limit
      if (currentStreak > 0) {
        await saveStreakToHistory(currentStreak, lastCheck ?? today, today);
        await storage.write('lastBrokenDate', today);
      }
      newStreak = 0;
    }
    
    await storage.write('userStreak', newStreak.toString());
    await storage.write('lastStreakCheck', today);
    
    // Update best streak if needed
    int bestStreak = await getBestStreak();
    if (newStreak > bestStreak) {
      await storage.write('bestStreak', newStreak.toString());
    }
    
    return newStreak;
  }
  
  Future<void> saveStreakToHistory(int length, String start, String end) async {
    if (length <= 0) return;
    
    List<StreakRecord> history = await getStreakHistory();
    history.add(StreakRecord(
      length: length,
      startDate: start,
      endDate: end,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));
    
    // Keep last 50 streaks
    if (history.length > 50) {
      history = history.sublist(history.length - 50);
    }
    
    await storage.write('streakHistory', jsonEncode(history));
  }
  
  Future<StreakStats> getStreakStats() async {
    List<StreakRecord> history = await getStreakHistory();
    int current = await getCurrentStreak();
    int best = await getBestStreak();
    
    int totalStreaks = history.length;
    int totalDays = history.fold(0, (sum, record) => sum + record.length);
    double avgLength = totalStreaks > 0 ? totalDays / totalStreaks : 0;
    
    return StreakStats(
      currentStreak: current,
      bestStreak: best,
      totalStreaks: totalStreaks,
      totalDays: totalDays,
      averageStreakLength: avgLength,
      history: history,
    );
  }
}
```

### **Storage Keys**
```dart
- 'userStreak': Current streak (int)
- 'lastStreakCheck': Last update date (yyyy-MM-dd string)
- 'streakHistory': JSON array of StreakRecord objects
- 'bestStreak': Best streak ever (int)
- 'lastBrokenDate': When last streak broke (yyyy-MM-dd)
```

---

## 📱 **ANDROID NATIVE MODULE - USAGE TRACKING**

### **Method Channel Setup**

```dart
// Dart side
class UsageStatsModule {
  static const platform = MethodChannel('com.varaddev.brainbuddy/usage');
  
  // Check if permission is granted
  Future<bool> hasUsageStatsPermission() async {
    try {
      final bool result = await platform.invokeMethod('hasUsageStatsPermission');
      return result;
    } catch (e) {
      print('Error checking permission: $e');
      return false;
    }
  }
  
  // Request permission (opens settings)
  Future<bool> requestUsageStatsPermission() async {
    try {
      await platform.invokeMethod('requestUsageStatsPermission');
      return true;
    } catch (e) {
      print('Error requesting permission: $e');
      return false;
    }
  }
  
  // Get today's usage
  Future<Map<String, dynamic>> getTodayUsage() async {
    try {
      final Map<dynamic, dynamic> result = await platform.invokeMethod('getTodayUsage');
      return {
        'totalTime': result['totalTime'], // in minutes
        'totalTimeFormatted': result['totalTimeFormatted'], // "2h 30m"
        'apps': List<Map<String, dynamic>>.from(result['apps']),
        'appsCount': result['appsCount'],
      };
    } catch (e) {
      print('Error getting today usage: $e');
      throw Exception('Failed to get usage data');
    }
  }
  
  // Get per-app usage details
  Future<List<AppUsageDetail>> getAppUsageDetails() async {
    try {
      final List<dynamic> result = await platform.invokeMethod('getAppUsageDetails');
      return result.map((app) => AppUsageDetail.fromJson(app)).toList();
    } catch (e) {
      print('Error getting app details: $e');
      return [];
    }
  }
  
  // Get weekly usage (last 7 days)
  Future<List<DailyUsage>> getWeeklyUsage() async {
    try {
      final List<dynamic> result = await platform.invokeMethod('getWeeklyUsage');
      return result.map((day) => DailyUsage.fromJson(day)).toList();
    } catch (e) {
      print('Error getting weekly usage: $e');
      return [];
    }
  }
}
```

### **Kotlin Native Implementation**

**File**: `android/app/src/main/kotlin/com/varaddev/brainbuddy/UsageStatsModule.kt`

```kotlin
package com.varaddev.brainbuddy

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.provider.Settings
import android.os.Build
import androidx.annotation.NonNull
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class UsageStatsPlugin(private val context: Context) : MethodChannel.MethodCallHandler {
    
    private val TRACKED_APPS = setOf(
        "com.instagram.android",
        "com.google.android.youtube",
        "com.zhiliaoapp.musically", // TikTok
        "com.snapchat.android",
        "com.facebook.katana",
        "com.twitter.android",
        "com.reddit.frontpage",
        "com.netflix.mediaclient",
        "com.spotify.music",
        "com.facebook.orca",
        "com.pinterest"
    )
    
    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: MethodChannel.Result) {
        when (call.method) {
            "hasUsageStatsPermission" -> {
                result.success(hasUsageStatsPermission())
            }
            "requestUsageStatsPermission" -> {
                openUsageAccessSettings()
                result.success(null)
            }
            "getTodayUsage" -> {
                result.success(getTodayUsage())
            }
            "getAppUsageDetails" -> {
                result.success(getAppUsageDetails())
            }
            "getWeeklyUsage" -> {
                result.success(getWeeklyUsage())
            }
            else -> {
                result.notImplemented()
            }
        }
    }
    
    private fun hasUsageStatsPermission(): Boolean {
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                android.os.Process.myUid(),
                context.packageName
            )
        } else {
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                android.os.Process.myUid(),
                context.packageName
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }
    
    private fun openUsageAccessSettings() {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
        intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
        context.startActivity(intent)
    }
    
    private fun calculateAppUsageFromEvents(startTime: Long, endTime: Long): Map<String, Long> {
        val usageStatsManager = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val usageEvents = usageStatsManager.queryEvents(startTime, endTime)
        
        val appUsageTimes = mutableMapOf<String, Long>()
        val appStartTimes = mutableMapOf<String, Long>()
        
        while (usageEvents.hasNextEvent()) {
            val event = UsageEvents.Event()
            usageEvents.getNextEvent(event)
            
            if (!TRACKED_APPS.contains(event.packageName)) continue
            
            when (event.eventType) {
                UsageEvents.Event.ACTIVITY_RESUMED -> {
                    appStartTimes[event.packageName] = event.timeStamp
                }
                UsageEvents.Event.ACTIVITY_PAUSED -> {
                    appStartTimes[event.packageName]?.let { startTime ->
                        val sessionDuration = event.timeStamp - startTime
                        if (sessionDuration > 0) {
                            appUsageTimes[event.packageName] = 
                                appUsageTimes.getOrDefault(event.packageName, 0L) + sessionDuration
                        }
                    }
                    appStartTimes.remove(event.packageName)
                }
            }
        }
        
        // Handle apps still running
        val finalTime = minOf(System.currentTimeMillis(), endTime)
        appStartTimes.forEach { (packageName, startTime) ->
            val sessionDuration = finalTime - startTime
            if (sessionDuration > 0) {
                appUsageTimes[packageName] = 
                    appUsageTimes.getOrDefault(packageName, 0L) + sessionDuration
            }
        }
        
        return appUsageTimes
    }
    
    private fun getTodayUsage(): Map<String, Any> {
        val calendar = Calendar.getInstance()
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        
        val startTime = calendar.timeInMillis
        val endTime = System.currentTimeMillis()
        
        val appUsageTimes = calculateAppUsageFromEvents(startTime, endTime)
        val totalMillis = appUsageTimes.values.sum()
        val totalMinutes = (totalMillis / 1000 / 60).toInt()
        
        return mapOf(
            "totalTime" to totalMinutes,
            "totalTimeFormatted" to formatMinutes(totalMinutes),
            "apps" to appUsageTimes.keys.toList(),
            "appsCount" to appUsageTimes.size
        )
    }
    
    private fun getAppUsageDetails(): List<Map<String, Any>> {
        val calendar = Calendar.getInstance()
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        
        val startTime = calendar.timeInMillis
        val endTime = System.currentTimeMillis()
        
        val appUsageTimes = calculateAppUsageFromEvents(startTime, endTime)
        val packageManager = context.packageManager
        
        return appUsageTimes.map { (packageName, timeMillis) ->
            val appName = try {
                val appInfo = packageManager.getApplicationInfo(packageName, 0)
                packageManager.getApplicationLabel(appInfo).toString()
            } catch (e: Exception) {
                packageName
            }
            
            val minutes = (timeMillis / 1000 / 60).toInt()
            
            mapOf(
                "name" to appName,
                "packageName" to packageName,
                "time" to minutes,
                "timeFormatted" to formatMinutes(minutes)
            )
        }.sortedByDescending { (it["time"] as Int) }
    }
    
    private fun getWeeklyUsage(): List<Map<String, Any>> {
        val weeklyData = mutableListOf<Map<String, Any>>()
        val calendar = Calendar.getInstance()
        
        for (i in 6 downTo 0) {
            calendar.timeInMillis = System.currentTimeMillis()
            calendar.add(Calendar.DAY_OF_YEAR, -i)
            
            val startOfDay = calendar.clone() as Calendar
            startOfDay.set(Calendar.HOUR_OF_DAY, 0)
            startOfDay.set(Calendar.MINUTE, 0)
            startOfDay.set(Calendar.SECOND, 0)
            startOfDay.set(Calendar.MILLISECOND, 0)
            
            val endOfDay = calendar.clone() as Calendar
            endOfDay.set(Calendar.HOUR_OF_DAY, 23)
            endOfDay.set(Calendar.MINUTE, 59)
            endOfDay.set(Calendar.SECOND, 59)
            endOfDay.set(Calendar.MILLISECOND, 999)
            
            val appUsageTimes = calculateAppUsageFromEvents(
                startOfDay.timeInMillis,
                endOfDay.timeInMillis
            )
            
            val totalMillis = appUsageTimes.values.sum()
            val totalMinutes = (totalMillis / 1000 / 60).toInt()
            
            val topApps = appUsageTimes.map { (packageName, timeMillis) ->
                mapOf(
                    "packageName" to packageName,
                    "time" to (timeMillis / 1000 / 60).toInt()
                )
            }.sortedByDescending { it["time"] as Int }.take(3)
            
            weeklyData.add(mapOf(
                "date" to SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date(startOfDay.timeInMillis)),
                "totalTime" to totalMinutes,
                "topApps" to topApps
            ))
        }
        
        return weeklyData
    }
    
    private fun formatMinutes(totalMinutes: Int): String {
        if (totalMinutes == 0) return "0m"
        
        val hours = totalMinutes / 60
        val minutes = totalMinutes % 60
        
        return when {
            hours > 0 && minutes > 0 -> "${hours}h ${minutes}m"
            hours > 0 -> "${hours}h"
            else -> "${minutes}m"
        }
    }
}

// Registration in MainActivity
class MainActivity: FlutterActivity() {
    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, 
            "com.varaddev.brainbuddy/usage").setMethodCallHandler(
            UsageStatsPlugin(this)
        )
    }
}
```

### **AndroidManifest.xml Permissions**

```xml
<uses-permission android:name="android.permission.PACKAGE_USAGE_STATS" 
    tools:ignore="ProtectedPermissions" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

---

## 🔄 **BACKGROUND PROCESSING**

### **Background Task System**

Use **workmanager** package for periodic background checks:

```dart
import 'package:workmanager/workmanager.dart';

// Initialize in main()
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Workmanager().initialize(callbackDispatcher, isInDebugMode: kDebugMode);
  runApp(MyApp());
}

// Background callback
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      // Initialize dependencies
      final usageModule = UsageStatsModule();
      final notificationService = NotificationService();
      final storage = StorageService();
      
      // Check permission
      bool hasPermission = await usageModule.hasUsageStatsPermission();
      if (!hasPermission) return Future.value(true);
      
      // Get current usage
      final usage = await usageModule.getTodayUsage();
      final dailyLimit = await storage.getDailyLimit();
      
      // Store usage history
      await storage.storeUsageSnapshot(usage);
      
      // Calculate percentage
      int usageMinutes = usage['totalTime'];
      double percentage = (usageMinutes / dailyLimit) * 100;
      
      // Send notification if needed
      if (percentage >= 50) {
        await notificationService.sendBrainHealthNotification(
          usageMinutes,
          dailyLimit,
        );
      }
      
      return Future.value(true);
    } catch (e) {
      print('Background task error: $e');
      return Future.value(false);
    }
  });
}

// Register periodic task
void setupBackgroundTasks() {
  Workmanager().registerPeriodicTask(
    "brainbuddy_usage_check",
    "usageCheck",
    frequency: Duration(minutes: 30),
    constraints: Constraints(
      networkType: NetworkType.not_required,
      requiresBatteryNotLow: false,
      requiresCharging: false,
      requiresDeviceIdle: false,
      requiresStorageNotLow: false,
    ),
    existingWorkPolicy: ExistingWorkPolicy.replace,
  );
}
```

### **App Lifecycle Management**

```dart
class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    setupBackgroundTasks();
  }
  
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // App came to foreground - refresh data
      _refreshAppData();
    } else if (state == AppLifecycleState.paused) {
      // App going to background - ensure background task running
      setupBackgroundTasks();
    }
  }
}
```

---

## 💾 **DATA PERSISTENCE**

### **Storage Structure**

Use **Hive** or **SharedPreferences**:

```dart
// User data
- 'userName': String (user's display name)
- 'permissionsRequested': bool

// Settings
- 'dailyLimit': int (minutes)
- 'notificationsEnabled': bool

// Streaks
- 'userStreak': int (current streak)
- 'bestStreak': int (best streak ever)
- 'lastStreakCheck': String (yyyy-MM-dd)
- 'streakHistory': JSON string (List<StreakRecord>)
- 'lastBrokenDate': String (yyyy-MM-dd)

// Notifications
- 'last_processed_usage': int (minutes)
- 'last_notification_time': int (timestamp)
- 'testNotificationSent': bool

// Usage history
- 'usage_history_{yyyy-MM-dd}': JSON string (List<UsageSnapshot>)
  - Keep last 7 days
  - 96 entries per day (every 15 minutes)
```

### **Storage Service**

```dart
class StorageService {
  final _storage = GetStorage(); // or SharedPreferences
  
  // Settings
  Future<void> setDailyLimit(int minutes) async {
    await _storage.write('dailyLimit', minutes);
  }
  
  Future<int> getDailyLimit() async {
    return _storage.read('dailyLimit') ?? 120; // Default 2 hours
  }
  
  // Streaks
  Future<void> setCurrentStreak(int streak) async {
    await _storage.write('userStreak', streak);
  }
  
  Future<int> getCurrentStreak() async {
    return _storage.read('userStreak') ?? 0;
  }
  
  // Usage history
  Future<void> storeUsageSnapshot(Map<String, dynamic> usage) async {
    String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    String key = 'usage_history_$today';
    
    List<dynamic> history = _storage.read(key) ?? [];
    history.add({
      ...usage,
      'timestamp': DateTime.now().toIso8601String(),
      'source': 'background_task',
    });
    
    // Keep last 96 entries (24 hours * 4 per hour)
    if (history.length > 96) {
      history = history.sublist(history.length - 96);
    }
    
    await _storage.write(key, history);
    
    // Cleanup old days (keep last 7)
    await _cleanupOldHistory();
  }
  
  Future<void> _cleanupOldHistory() async {
    DateTime sevenDaysAgo = DateTime.now().subtract(Duration(days: 7));
    // Remove keys older than 7 days
    // Implementation depends on storage solution
  }
}
```

---

## 🎨 **DESIGN SYSTEM**

### **Color Palette**

```dart
class AppColors {
  // Primary
  static const primaryIndigo = Color(0xFF6366F1);
  static const primaryIndigoDark = Color(0xFF4F46E5);
  
  // Success
  static const successGreen = Color(0xFF10B981);
  static const successGreenDark = Color(0xFF059669);
  
  // Warning
  static const warningYellow = Color(0xFFF59E0B);
  static const warningOrange = Color(0xFFD97706);
  
  // Danger
  static const dangerRed = Color(0xFFEF4444);
  static const dangerRedDark = Color(0xFFDC2626);
  
  // Accent
  static const accentPurple = Color(0xFF8B5CF6);
  
  // Neutrals
  static const gray50 = Color(0xFFF9FAFB);
  static const gray100 = Color(0xFFF3F4F6);
  static const gray200 = Color(0xFFE5E7EB);
  static const gray300 = Color(0xFFD1D5DB);
  static const gray400 = Color(0xFF9CA3AF);
  static const gray500 = Color(0xFF6B7280);
  static const gray600 = Color(0xFF4B5563);
  static const gray700 = Color(0xFF374151);
  static const gray800 = Color(0xFF1F2937);
  static const gray900 = Color(0xFF111827);
  
  // Usage health colors
  static const healthGreen = Color(0xFF10B981);
  static const healthYellow = Color(0xFFFBBF24);
  static const healthOrange = Color(0xFFF59E0B);
  static const healthRed = Color(0xFFEF4444);
}
```

### **Typography**

```dart
class AppTextStyles {
  static const displayLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.gray900,
  );
  
  static const headlineLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.gray900,
  );
  
  static const titleLarge = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.gray800,
  );
  
  static const bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.gray700,
  );
  
  static const bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.gray600,
  );
  
  static const labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.gray500,
  );
}
```

### **Component Styles**

```dart
class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary: AppColors.primaryIndigo,
      secondary: AppColors.accentPurple,
      error: AppColors.dangerRed,
      background: Colors.white,
      surface: Colors.white,
    ),
    cardTheme: CardTheme(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      margin: EdgeInsets.all(8),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryIndigo,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      selectedItemColor: AppColors.primaryIndigo,
      unselectedItemColor: AppColors.gray400,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
  );
}
```

---

## 📦 **REQUIRED PACKAGES**

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # State Management
  flutter_bloc: ^8.1.3  # or provider, riverpod
  equatable: ^2.0.5
  
  # Storage
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  shared_preferences: ^2.2.2
  
  # Notifications
  flutter_local_notifications: ^16.3.0
  timezone: ^0.9.2
  
  # Background Tasks
  workmanager: ^0.5.2
  
  # Charts
  fl_chart: ^0.66.0
  
  # Animations
  lottie: ^3.0.0
  
  # UI
  google_fonts: ^6.1.0
  intl: ^0.19.0
  
  # Utilities
  path_provider: ^2.1.2
  permission_handler: ^11.2.0
  
  # Platform
  flutter_displaymode: ^0.6.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
  hive_generator: ^2.0.1
  build_runner: ^2.4.8
```

---

## 🏗️ **PROJECT ARCHITECTURE**

### **Folder Structure**

```
lib/
├── main.dart
├── app.dart
│
├── core/
│   ├── constants/
│   │   ├── app_constants.dart
│   │   ├── colors.dart
│   │   └── tracked_apps.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── text_styles.dart
│   ├── utils/
│   │   ├── time_formatter.dart
│   │   └── validators.dart
│   └── errors/
│       └── exceptions.dart
│
├── data/
│   ├── models/
│   │   ├── app_usage.dart
│   │   ├── daily_usage.dart
│   │   ├── streak_record.dart
│   │   └── user_settings.dart
│   ├── repositories/
│   │   ├── usage_repository.dart
│   │   ├── settings_repository.dart
│   │   └── streak_repository.dart
│   └── datasources/
│       ├── local/
│       │   └── storage_service.dart
│       └── native/
│           └── usage_stats_module.dart
│
├── domain/
│   ├── entities/
│   │   ├── usage_data.dart
│   │   └── streak.dart
│   └── usecases/
│       ├── get_usage.dart
│       ├── update_streak.dart
│       └── send_notification.dart
│
├── presentation/
│   ├── screens/
│   │   ├── login/
│   │   │   ├── login_screen.dart
│   │   │   └── login_bloc.dart
│   │   ├── home/
│   │   │   ├── home_screen.dart
│   │   │   ├── home_bloc.dart
│   │   │   └── widgets/
│   │   │       ├── brain_animation.dart
│   │   │       ├── usage_card.dart
│   │   │       ├── streak_card.dart
│   │   │       └── top_apps_list.dart
│   │   ├── usage/
│   │   │   ├── usage_screen.dart
│   │   │   ├── usage_bloc.dart
│   │   │   └── widgets/
│   │   │       ├── weekly_chart.dart
│   │   │       └── stats_card.dart
│   │   └── settings/
│   │       ├── settings_screen.dart
│   │       ├── settings_bloc.dart
│   │       └── widgets/
│   │           ├── time_picker_modal.dart
│   │           └── permission_card.dart
│   │
│   └── widgets/
│       ├── app_button.dart
│       ├── app_card.dart
│       └── loading_indicator.dart
│
└── services/
    ├── notification_service.dart
    ├── background_service.dart
    └── permission_service.dart
```

---

## 🔧 **SPECIAL IMPLEMENTATION NOTES**

### **1. Permissions Modal After Login**

```dart
// Show permissions modal 1 second after navigation to main app
Future<void> checkAndShowPermissions() async {
  String? userName = await storage.read('userName');
  bool? permissionsRequested = await storage.read('permissionsRequested');
  
  if (userName != null && permissionsRequested != true) {
    await Future.delayed(Duration(seconds: 1));
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PermissionsModal(
        onComplete: () async {
          await storage.write('permissionsRequested', true);
          // Initialize background services
        },
      ),
    );
  }
}
```

### **2. Permission Status Polling**

When permissions modal is showing step 1 (usage access):
```dart
Timer? _permissionCheckTimer;

void startPermissionPolling() {
  _permissionCheckTimer = Timer.periodic(Duration(seconds: 2), (timer) async {
    bool hasPermission = await usageModule.hasUsageStatsPermission();
    if (hasPermission) {
      // Auto-advance to next step
      setState(() => _currentStep = 1);
      timer.cancel();
    }
  });
}

@override
void dispose() {
  _permissionCheckTimer?.cancel();
  super.dispose();
}
```

### **3. App State Monitoring**

```dart
// Detect when user returns from settings
@override
void didChangeAppLifecycleState(AppLifecycleState state) {
  if (state == AppLifecycleState.resumed) {
    // Check if permissions granted
    _recheckPermissions();
    // Refresh usage data
    _loadUsageData();
  }
}
```

### **4. Notification Cooldown Implementation**

```dart
class NotificationService {
  static DateTime? _lastNotificationTime;
  static const cooldownDuration = Duration(seconds: 30);
  static bool _notificationInProgress = false;
  
  Future<bool> sendBrainHealthNotification(int usage, int limit) async {
    // Check mutex
    if (_notificationInProgress) {
      print('Notification already in progress');
      return false;
    }
    
    // Check cooldown
    if (_lastNotificationTime != null) {
      final elapsed = DateTime.now().difference(_lastNotificationTime!);
      if (elapsed < cooldownDuration) {
        print('Notification cooldown active');
        return false;
      }
    }
    
    _notificationInProgress = true;
    
    try {
      // Send notification logic
      await _sendNotification();
      _lastNotificationTime = DateTime.now();
      return true;
    } finally {
      _notificationInProgress = false;
    }
  }
}
```

### **5. Zero Usage Handling**

```dart
// Handle case where no tracked apps were used
if (appUsageTimes.isEmpty || totalMinutes == 0) {
  return UsageData(
    totalTime: 0,
    totalTimeFormatted: '0m',
    apps: [],
    appsCount: 0,
  );
}
```

### **6. Streak Milestone Checking**

```dart
// Only send streak notifications for significant events
Future<void> checkStreakMilestones(int streak, int bestStreak) async {
  bool isNewBest = streak > bestStreak && streak > 7;
  bool isWeeklyMilestone = streak > 0 && streak % 7 == 0 && streak >= 14;
  
  if (isNewBest) {
    await sendStreakNotification(
      title: '🏆 New Best Streak!',
      body: 'Amazing! You\'ve reached a $streak-day streak - your best ever!',
    );
  } else if (isWeeklyMilestone) {
    await sendStreakNotification(
      title: '🔥 Streak Milestone!',
      body: '$streak days strong! Keep up the great work!',
    );
  }
}
```

---

## ✅ **TESTING REQUIREMENTS**

### **Unit Tests**
- Time formatting functions
- Usage calculation logic
- Streak update algorithm
- Notification trigger conditions
- Storage operations

### **Widget Tests**
- All screen layouts
- Button interactions
- Form validation
- Navigation flows
- State changes

### **Integration Tests**
- End-to-end user flows
- Permission request flows
- Background task execution
- Notification delivery
- Native module communication

---

## 🚀 **BUILD & DEPLOYMENT**

### **Android Build Configuration**

```gradle
// android/app/build.gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        applicationId "com.varaddev.brainbuddy"
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
    }
    
    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            shrinkResources true
        }
    }
}
```

### **iOS Configuration** (Limited functionality)

```
- No usage tracking (API not available)
- All UI features work
- Notifications work
- Settings management works
- Show message: "Usage tracking only available on Android"
```

---

## 📝 **FINAL CHECKLIST**

Ensure the following are implemented:

✅ **Screens**:
- [ ] Login/Onboarding screen
- [ ] Home dashboard with brain animation
- [ ] Usage analytics screen with charts
- [ ] Settings screen with all options

✅ **Core Features**:
- [ ] Native usage tracking (Android)
- [ ] Permission request flow
- [ ] Daily limit configuration
- [ ] Streak system with history
- [ ] 5-state brain health visualization

✅ **Notifications**:
- [ ] 4 notification channels
- [ ] Smart brain health messages
- [ ] Milestone notifications
- [ ] Streak notifications
- [ ] Daily motivation
- [ ] Anti-spam system (30s cooldown)

✅ **Background Processing**:
- [ ] Workmanager periodic tasks
- [ ] 30-minute check intervals
- [ ] Usage history storage
- [ ] Auto-notification triggers

✅ **Data & Storage**:
- [ ] All settings persisted
- [ ] Streak history maintained
- [ ] Usage snapshots (last 7 days)
- [ ] Migration handling

✅ **Polish**:
- [ ] Pull-to-refresh on all screens
- [ ] Loading states
- [ ] Error handling
- [ ] Empty states
- [ ] Smooth animations
- [ ] Proper keyboard handling
- [ ] Accessibility support

✅ **Platform Specific**:
- [ ] Android: Full functionality
- [ ] iOS: UI only with appropriate messages
- [ ] Proper permissions handling per platform

---

## 🎯 **SUCCESS CRITERIA**

The Flutter app should:
1. **Match React Native version feature-for-feature**
2. **Use native Android usage tracking API correctly**
3. **Show beautiful, responsive UI on all screen sizes**
4. **Send intelligent, non-spammy notifications**
5. **Track streaks accurately with proper history**
6. **Run background tasks reliably**
7. **Handle permissions gracefully**
8. **Work offline (no network required)**
9. **Be performant (60 FPS animations)**
10. **Follow Flutter best practices and clean architecture**

---

## 📚 **ADDITIONAL REFERENCES**

**Package Documentation**:
- flutter_local_notifications: https://pub.dev/packages/flutter_local_notifications
- workmanager: https://pub.dev/packages/workmanager
- fl_chart: https://pub.dev/packages/fl_chart
- lottie: https://pub.dev/packages/lottie
- hive: https://pub.dev/packages/hive

**Android APIs**:
- UsageStatsManager: https://developer.android.com/reference/android/app/usage/UsageStatsManager
- UsageEvents: https://developer.android.com/reference/android/app/usage/UsageEvents

**Flutter Guides**:
- Platform Channels: https://docs.flutter.dev/platform-integration/platform-channels
- Background Processing: https://docs.flutter.dev/platform-integration/android/background-processing
- Notifications: https://docs.flutter.dev/platform-integration/notifications

---

**END OF PROMPT**

This prompt contains every detail needed to recreate BrainBuddy as a complete Flutter application. Use it with AI code generators, development teams, or as a comprehensive specification document for manual implementation.
