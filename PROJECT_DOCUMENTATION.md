# BrainBuddy - Complete Project Documentation

## Project Overview

**BrainBuddy** is a comprehensive digital wellness application built with React Native and Expo that helps users track and manage their "brain rot" app usage (social media apps that are considered potentially harmful to mental health when used excessively). The app provides real-time visualization of brain health based on usage patterns, intelligent notifications, streak tracking, and detailed analytics.

**Current Stack:** React Native + Expo (Android & iOS)
**Target Platform:** Android (primary), iOS (UI only - no usage tracking)

---

## Core Features & Functionalities

### 1. **User Onboarding & Authentication**
- **Login Screen**: Simple name-based onboarding system
  - User enters their name
  - Stores username in AsyncStorage
  - First-time users are guided through permission setup
  - Existing users automatically navigate to main app
  - Location: `src/screens/LoginScreen.js`

### 2. **Permission Management System**
- **Two-Step Permission Flow** via modal:
  - **Step 1: Usage Statistics Permission** (Android)
    - Opens Android's Usage Access Settings
    - Polls for permission status every 2 seconds
    - Auto-advances to next step when granted
    - Shows visual feedback and guidance
  - **Step 2: Notification Permission**
    - Requests notification permissions
    - Required for all notification features
  - **Smart Detection**:
    - Monitors app state changes
    - Detects when user returns from settings
    - Auto-closes modal when both permissions granted
  - Location: `src/components/PermissionsModal.js`

### 3. **Native Usage Tracking (Android Only)**

#### **Custom Native Module Integration**
- **Kotlin-based Native Module**: `UsageStatsModule.kt`
  - Uses Android's `UsageStatsManager` API
  - Tracks foreground time via `UsageEvents`
  - Calculates precise session durations
  - Handles ongoing sessions at query time

#### **Tracked Social Media Apps**
```javascript
- Instagram (com.instagram.android)
- YouTube (com.google.android.youtube)
- TikTok (com.zhiliaoapp.musically)
- Snapchat (com.snapchat.android)
- Facebook (com.facebook.katana)
- Twitter (com.twitter.android)
- Reddit (com.reddit.frontpage)
- Netflix (com.netflix.mediaclient)
- Spotify (com.spotify.music)
- Messenger (com.facebook.orca)
- Pinterest (com.pinterest)
```

#### **Usage Data Features**
- **Real-time tracking**: Queries usage from midnight (00:00) to current time
- **Today's usage**: Total time and per-app breakdown
- **Weekly analytics**: Last 7 days with daily totals
- **App details**: Package name, display name, usage time, formatted times
- **Zero-usage handling**: Gracefully handles days with no tracked app usage

#### **Native Module Methods**
```javascript
- hasUsageStatsPermission(): Check if permission is granted
- requestUsageStatsPermission(): Open usage access settings
- getTodayUsage(): Get today's total usage
- getAppUsageDetails(): Detailed per-app usage
- getWeeklyUsage(): 7-day historical data with top apps per day
```

### 4. **Brain Health Visualization**

#### **Dynamic Brain Animation**
- **Lottie Animation**: `assets/brain.json`
- **5 Health States** based on usage percentage:
  1. **Healthy (0-25%)**: 
     - Bright, vibrant colors
     - Smooth pulsing animation
     - Orbital particles
     - Sparkle effects (4 layers)
  2. **Tired (25-50%)**:
     - Slower animations
     - Reduced glow intensity
  3. **Strained (50-75%)**:
     - Dimmer colors
     - Particle effects reduced
  4. **Damaged (75-100%)**:
     - Warning red tones
     - Smoke effects appear
     - Minimal particle effects
  5. **Critical (100%+)**:
     - Maximum smoke effects
     - No positive particle effects
     - Pulsing warning states

#### **Animation System Details**
- **8 Particle Systems**: Floating particles with varied durations
- **3 Orbital Systems**: Circling effects for healthy states
- **4 Sparkle Layers**: Twinkling star effects
- **3 Smoke Layers**: Damage indicators for unhealthy states
- **Adaptive Speed**: Animation speed scales with health (0.2x to 1.0x)
- **Glow Effects**: Color-changing aura based on health
- Location: `src/components/BrainAnimation.js`

### 5. **Home Screen Dashboard**

#### **Main Features**
- **Large Brain Visualization**: Center stage with dynamic animations
- **Usage Statistics**:
  - Total time used today (formatted: "2h 30m")
  - Percentage of daily limit used
  - Color-coded progress (green → yellow → red)
  - Circular progress indicator
  
- **Streak Display**:
  - Current streak counter with 🔥 emoji
  - Best streak record
  - Visual celebration for milestones

- **Top Apps Section**:
  - Shows top 3 most-used apps
  - App icons (Ionicons)
  - Color-coded app cards
  - Usage time per app
  - Formatted time display

- **Brain Health Message**:
  - Dynamic message based on current health state
  - Personalized feedback
  - Dismissible tooltip

#### **Auto-Refresh System**
- Pull-to-refresh functionality
- Auto-refresh on app resume
- Background update integration
- Permission state monitoring
- Location: `src/screens/HomeScreen.js` (1208 lines)

### 6. **Usage Analytics Screen**

#### **Data Visualizations**
1. **Today's Stats Card**:
   - Total time used
   - Number of tracked apps used
   - Top most-used app with icon
   - Comparison with yesterday

2. **Weekly Chart** (Bar Chart):
   - 7-day visual bar graph (react-native-chart-kit)
   - Daily usage bars
   - Color-coded by usage level
   - Interactive tooltips
   - Average usage line

3. **Weekly Statistics**:
   - Weekly most-used app
   - 7-day average usage
   - Trend indicators (up/down arrows)
   - Percentage comparisons

#### **Permission Handling**
- Empty state with permission request
- Automatic refresh when permission granted
- Background polling when permission missing
- Location: `src/screens/UsageScreen.js` (918 lines)

### 7. **Settings & Configuration**

#### **Daily Limit Configuration**
- **Time Picker Modal**:
  - Hours slider (0-12)
  - Minutes slider (0-55, step: 5)
  - Real-time preview
  - Visual confirmation on save

#### **Permission Management**
- **Usage Access**:
  - Status indicator (granted/not granted)
  - "Grant Access" button → opens settings
  - "Refresh Status" to recheck
  - Clear status messages

- **Notification Settings**:
  - Toggle switch for all notifications
  - Persists to AsyncStorage
  - Affects all notification channels

#### **Streak Management**
- **Streak Statistics Display**:
  - Current streak
  - Best streak
  - Total streaks earned
  - Average streak length
  - Complete streak history with dates
  
- **Reset Streak**:
  - Confirmation modal
  - Dangerous action warning
  - Toast feedback

#### **App Information**
- Version number
- Package details
- Reset to defaults option
- Background service status viewer

#### **Testing & Debugging Tools**
- Background service test component
- Notification test buttons
- Service status monitoring
- Location: `src/screens/SettingsScreen.js` (1214 lines)

### 8. **Streak System**

#### **Streak Logic**
- **Success Criteria**: Daily usage ≤ daily limit
- **Streak Increments**: +1 for each successful day
- **Streak Breaks**: Usage > daily limit
- **Missed Days Detection**: Resets streak if last check wasn't yesterday

#### **Streak History**
- Records all broken streaks
- Stores start/end dates
- Tracks streak length
- Maintains last 50 streaks
- Calculates statistics:
  - Total streaks
  - Average length
  - Best streak
  - Total successful days

#### **Persistence**
- AsyncStorage keys:
  - `userStreak`: Current streak
  - `lastStreakCheck`: Last update date
  - `streakHistory`: Historical records
  - `lastBrokenDate`: When last broken
- Location: `src/utils/streaks.js`

### 9. **Intelligent Notification System**

#### **Multiple Notification Channels (Android)**
1. **Usage Milestones** (HIGH priority):
   - 50%, 75%, 90% usage alerts
   - Daily limit reached
   - Daily limit exceeded
   - Vibration pattern: [0, 250, 250, 250]

2. **Brain Health Alerts** (MAX priority):
   - Critical brain health warnings
   - Overuse alerts
   - Emergency notifications
   - Vibration pattern: [0, 500, 250, 500]

3. **Streak Updates** (DEFAULT priority):
   - Streak achievements
   - Milestone celebrations (7, 14, 30 days)
   - Streak warning (risk of breaking)
   - New best streak alerts
   - Vibration pattern: [0, 250, 250, 250]

4. **Daily Motivation** (LOW priority):
   - Morning motivational messages
   - Tips and encouragement
   - Scheduled at 9:00 AM daily
   - Vibration pattern: [0, 250]

#### **Smart Notification Service**

**Brain Health Messages by State**:
```javascript
HEALTHY (0-25%):
- "Your brain feels amazing! {usage}/{limit} minutes used. Keep this glow alive 🌱"
- "Neurons are smiling! Only {usage}/{limit} minutes — balance looks perfect 💚"

TIRED (25-50%):
- "Your brain is yawning 😪 {usage}/{limit} minutes — maybe stretch or hydrate?"
- "Neurons are slowing down. {usage}/{limit} minutes in — take a mindful break ✨"

STRAINED (50-75%):
- "Brain strain alert 🚨 {usage}/{limit} minutes — how about a quick walk?"
- "Too much scrolling 😵 {usage}/{limit} minutes — your neurons need fresh air!"

DAMAGED (75-100%):
- "Overuse detected! {usage}/{limit} minutes — your brain is overheating 🔥"
- "Ouch… {usage}/{limit} minutes of nonstop input. Give your neurons relief 🛑"

CRITICAL (100%+):
- "CRITICAL 🚨 {usage}/{limit} minutes! Your brain is in meltdown mode!"
- "Emergency! {usage}/{limit} minutes — neurons are shutting down 💥"
```

**Anti-Spam Features**:
- 30-second cooldown between notifications
- Mutex lock to prevent race conditions
- Deduplication of similar messages
- Notification priority management
- Location: `src/services/SmartNotificationService.js`

#### **Notification Manager**
- **Initialization**:
  - Sets up all channels
  - Requests permissions
  - Configures listeners
  
- **Scheduled Notifications**:
  - Daily motivation at 9 AM
  - Custom trigger times
  - Repeating schedules

- **Event Handlers**:
  - Foreground notification received
  - User interaction responses
  - Background notification actions

- Location: `src/services/NotificationManager.js` (463 lines)

### 10. **Background Service System**

#### **Multi-Layer Background Architecture**

**Layer 1: Improved Background Service**
- Uses `react-native-background-actions`
- Keeps service alive with foreground notification
- App state monitoring (foreground/background)
- 30-minute check intervals
- Features:
  - Background task lifecycle management
  - Notification channel setup
  - Permission requests (including battery optimization)
  - HeadlessJS integration
  - Scheduled usage checks
- Location: `src/services/ImprovedBackgroundService.js` (466 lines)

**Layer 2: HeadlessJS Task (Android)**
- Runs even when app is completely closed
- Triggered by system events:
  - Device boot
  - Periodic alarms
  - Background fetch
- **HeadlessJS Handler** (`HeadlessTask.js`):
  - Checks usage permissions
  - Fetches current usage
  - Stores usage history (96 entries/day)
  - Sends notifications based on usage
  - 30-second timeout
- **Native Service** (`BrainBuddyHeadlessService.java`):
  - Extends `HeadlessJsTaskService`
  - Bridges Java to JS task
  - Configurable timeout

**Layer 3: Boot Receiver**
- Listens for `RECEIVE_BOOT_COMPLETED`
- Restarts background services after reboot
- Location: `android/app/src/main/java/com/varaddev/brainbuddy/BootReceiver.java`

#### **Background Service Features**
- Real-time usage monitoring
- Automatic notification triggers
- Usage history tracking
- Persistent across app closures
- Battery-optimized intervals

### 11. **Utility Functions & Helpers**

#### **Time Formatting** (`src/utils/FormatTime.js`)
```javascript
// Converts HH:MM:SS string to readable format
ConvertTimeToReadableFormat("2:30:45") → "2 hrs 30 m"

// Converts total minutes to readable format
ConvertMinutesToReadableFormat(150) → "2 hrs 30 m"

// Converts time strings to minutes
ConvertTimeStringToMinutes("2:30:00") → 150

// Converts time strings to milliseconds
ConvertTimeStringToMilliseconds("1:00:00") → 3600000
```

#### **App Data Management** (`src/utils/appData.js`)
- Centralized app definitions
- App icon mapping (Ionicons)
- Brand color associations
- Helper functions:
  - `getAppName(packageName)`
  - `getAppIcon(packageName)`
  - `getAppColor(packageName)`
  - `getAppInfo(packageName)`

#### **Usage Stats Utilities** (`src/utils/usageStats.js`)
- Default brainrot apps list
- AsyncStorage integration for custom app lists
- Wrapper functions for native module
- Error handling and fallbacks

#### **Notifications Utilities** (`src/utils/notifications.js`)
- Wrapper functions for Expo Notifications
- Pre-formatted notification templates
- Scheduling helpers
- Channel-specific sending logic

### 12. **Navigation Structure**

**Stack Navigator** (Root):
- Login Screen (initial route)
- Main Tab Navigator

**Bottom Tab Navigator** (Main):
- **Home Tab** (Ionicons: home/home-outline)
- **Usage Tab** (Ionicons: analytics/analytics-outline)
- **Settings Tab** (Ionicons: settings/settings-outline)

**Tab Bar Styling**:
- Active color: `#6366f1` (indigo)
- Inactive color: `#9ca3af` (gray)
- White background
- 60px height
- Custom padding

### 13. **Data Persistence Strategy**

#### **AsyncStorage Keys**
```javascript
// User data
- userName: User's display name
- permissionsRequested: Permission flow completion flag

// Settings
- dailyLimit: Daily usage limit (in minutes)
- notificationsEnabled: Notification toggle state

// Streaks
- userStreak: Current active streak
- lastStreakCheck: Last check date (YYYY-MM-DD)
- streakHistory: Array of historical streak records
- lastBrokenDate: Date of last broken streak

// Notifications
- notificationPermissionGranted: Boolean
- notificationPermissionDenied: Boolean
- testNotificationSent: Test notification flag
- last_processed_usage: Last usage value processed (anti-duplicate)

// Background service
- usage_history_YYYY-MM-DD: Daily usage snapshots (96 entries max)
- last_notification_time: Timestamp of last notification
```

### 14. **Design System & UI/UX**

#### **Color Palette**
```javascript
Primary (Indigo): #6366f1, #4f46e5
Success (Green): #10b981, #059669
Warning (Yellow): #f59e0b, #d97706
Danger (Red): #ef4444, #dc2626
Purple: #8b5cf6
```

#### **Typography**
- Titles: 32px, bold (700)
- Subtitles: 16-18px, medium (500-600)
- Body: 14-16px, normal (400)
- Captions: 12-14px, medium (500)

#### **Components**
- Rounded corners: 12-16px
- Shadows: Subtle elevations
- Cards: White background, gray borders
- Gradients: Linear gradients for important sections
- Icons: Ionicons library throughout

#### **Animations**
- Pull-to-refresh spinner
- Lottie brain animation (complex)
- Fade in/out transitions
- Smooth scroll animations
- Button press feedback

### 15. **Android Specific Configuration**

#### **Permissions** (AndroidManifest.xml equivalent)
```xml
android.permission.PACKAGE_USAGE_STATS (special permission)
android.permission.WAKE_LOCK
android.permission.FOREGROUND_SERVICE
android.permission.RECEIVE_BOOT_COMPLETED
android.permission.VIBRATE
android.permission.USE_FULL_SCREEN_INTENT
```

#### **Gradle Configuration** (`android/app/build.gradle`)
- Kotlin support enabled
- React Native and Expo integration
- Hermes engine enabled
- Notifee local maven repository
- Min SDK: From rootProject
- Target SDK: From rootProject
- Namespace: `com.varaddev.brainbuddy`
- Application ID: `com.varaddev.brainbuddy`

#### **Expo Config Plugins**
1. `expo-dev-client`: Development builds
2. `./plugins/withUsageStatsManager`: Custom usage stats config
3. `expo-notifications`: Notification configuration
4. `expo-task-manager`: Background task support
5. `expo-build-properties`: Android build customization (Notifee maven)

### 16. **Dependencies & Packages**

#### **Core Framework**
```json
"expo": "~53.0.20"
"react": "19.0.0"
"react-native": "0.79.5"
```

#### **Navigation**
```json
"@react-navigation/native": "^7.1.17"
"@react-navigation/stack": "^7.4.5"
"@react-navigation/bottom-tabs": "^7.4.6"
"react-native-screens": "~4.11.1"
"react-native-safe-area-context": "5.4.0"
"react-native-gesture-handler": "~2.24.0"
```

#### **Notifications & Background**
```json
"@notifee/react-native": "^9.1.8"
"expo-notifications": "~0.31.4"
"expo-background-fetch": "~13.1.6"
"expo-task-manager": "~13.1.6"
"react-native-background-actions": "^4.0.1"
```

#### **Native Modules & Permissions**
```json
"@brighthustle/react-native-usage-stats-manager": "^0.1.5"
"expo-device": "^7.1.4"
```

#### **UI & Animations**
```json
"lottie-react-native": "7.2.2"
"lottie-ios": "^4.5.1"
"expo-linear-gradient": "~14.1.5"
"react-native-chart-kit": "^6.12.0"
"react-native-svg": "15.11.2"
"react-native-reanimated": "~3.17.4"
"react-native-toast-message": "^2.3.3"
"@expo/vector-icons": "^14.1.0"
```

#### **Storage & Utilities**
```json
"@react-native-async-storage/async-storage": "2.1.2"
"expo-constants": "^17.1.7"
"expo-linking": "^7.1.7"
"expo-status-bar": "~2.2.3"
```

#### **Dev Dependencies**
```json
"@babel/core": "^7.20.0"
"@expo/config-plugins": "^10.1.2"
```

### 17. **Project Structure**

```
brainbuddy/
├── android/                          # Android native code
│   ├── app/
│   │   ├── src/main/java/com/varaddev/brainbuddy/
│   │   │   ├── UsageStatsModule.kt   # Native usage tracking (288 lines)
│   │   │   ├── UsageStatsPackage.kt  # Module package
│   │   │   ├── MainActivity.kt        # Main activity
│   │   │   ├── MainApplication.kt     # Application class
│   │   │   ├── BrainBuddyHeadlessService.java  # HeadlessJS service
│   │   │   └── BootReceiver.java      # Boot broadcast receiver
│   │   └── build.gradle              # App-level build config (178 lines)
│   ├── build.gradle                  # Project-level build config
│   ├── gradle.properties             # Gradle properties
│   ├── settings.gradle               # Gradle settings
│   └── gradle/wrapper/               # Gradle wrapper
│
├── assets/
│   ├── brain.json                    # Lottie brain animation
│   ├── icon.png                      # App icon
│   └── adaptive-icon.png             # Android adaptive icon
│
├── src/
│   ├── components/
│   │   ├── BrainAnimation.js         # Dynamic brain viz (1272 lines)
│   │   ├── PermissionsModal.js       # Permission flow (523 lines)
│   │   ├── BackgroundServiceStatus.js  # Debug component
│   │   └── ImprovedBackgroundServiceTest.js  # Testing component
│   │
│   ├── screens/
│   │   ├── LoginScreen.js            # Onboarding (203 lines)
│   │   ├── HomeScreen.js             # Main dashboard (1208 lines)
│   │   ├── UsageScreen.js            # Analytics (918 lines)
│   │   └── SettingsScreen.js         # Configuration (1214 lines)
│   │
│   ├── services/
│   │   ├── BackgroundService.js      # Background monitoring
│   │   ├── ImprovedBackgroundService.js  # Enhanced background (466 lines)
│   │   ├── NotificationManager.js    # Notification system (463 lines)
│   │   ├── SmartNotificationService.js  # Smart messaging (366 lines)
│   │   └── SimpleBackgroundService.js  # Fallback service
│   │
│   ├── utils/
│   │   ├── appData.js                # App definitions & icons
│   │   ├── usageStats.js             # Usage utilities
│   │   ├── streaks.js                # Streak logic (233 lines)
│   │   ├── FormatTime.js             # Time formatting (136 lines)
│   │   ├── notifications.js          # Notification helpers
│   │   ├── backgroundTest.js         # Background testing
│   │   └── index.js                  # Utility exports
│   │
│   └── native/
│       └── UsageStatsModule.js       # Native bridge (592 lines)
│
├── plugins/
│   ├── withUsageStatsManager.js      # Expo config plugin
│   └── usage-stats-plugin.js         # Alternative plugin
│
├── App.js                            # Root component (245 lines)
├── index.js                          # Entry point
├── HeadlessTask.js                   # HeadlessJS handler (114 lines)
├── app.json                          # Expo configuration
├── eas.json                          # EAS Build configuration
├── package.json                      # Dependencies
└── README.md                         # Project documentation (147 lines)
```

### 18. **Key Algorithms & Logic**

#### **Usage Calculation Algorithm**
```
1. Query UsageEvents from midnight (00:00) to now
2. For each event:
   - ACTIVITY_RESUMED → Record start time
   - ACTIVITY_PAUSED → Calculate session = pause - start
3. Handle still-running apps at query time
4. Aggregate total per package
5. Convert milliseconds to minutes
6. Format for display
```

#### **Brain Health Percentage**
```javascript
healthPercentage = 100 - ((currentUsage / dailyLimit) * 100)
// Clamped to 0-100 range
```

#### **Streak Update Logic**
```
1. Check if last update was today → skip if yes
2. Compare usage with daily limit
3. If usage ≤ limit:
   a. Check if last check was yesterday
   b. If yes → increment streak
   c. If no → reset to 1 (missed days)
4. If usage > limit:
   a. Save current streak to history
   b. Reset streak to 0
5. Update last check date to today
```

#### **Notification Trigger Logic**
```
1. Calculate usage percentage
2. Check notification cooldown (30s minimum)
3. Determine brain health state
4. Select random message from state category
5. Format with current usage/limit
6. Check notification mutex
7. Send via appropriate channel
8. Update last notification timestamp
```

### 19. **Edge Cases & Error Handling**

- **No usage permission**: Shows permission request UI, disables tracking
- **Zero usage days**: Displays "0 m" gracefully, maintains streak if under limit
- **App not installed**: Falls back to package name display
- **Background service killed**: Restarts on app resume and boot
- **Notification permission denied**: Silently fails, no crashes
- **Storage errors**: Falls back to default values
- **Native module unavailable**: Throws clear error messages
- **App state transitions**: Monitored and handled properly
- **Race conditions**: Mutex locks and cooldowns implemented
- **Duplicate notifications**: Anti-spam system prevents duplicates

### 20. **Performance Optimizations**

- **Memoization**: `useCallback` and `useMemo` throughout
- **Lazy loading**: Components load on demand
- **Efficient queries**: Native module uses indexed queries
- **Background intervals**: 30-minute checks (not continuous)
- **Storage limits**: History capped at 96 entries/day, 50 streaks
- **Animation optimization**: Native driver enabled where possible
- **Cooldown periods**: Prevent excessive API calls and notifications

### 21. **Testing & Debugging Features**

- **Background Service Status Viewer**: Shows service state, last check time
- **Test Notification Button**: Sends test notification on demand
- **Permission Refresh Button**: Manually recheck permissions
- **Streak Reset**: For testing streak logic
- **Console Logging**: Extensive logging throughout with emoji prefixes:
  - 🚀 Initialization
  - ✅ Success
  - ❌ Error
  - 🔄 Loading/Updating
  - 📱 Notifications
  - 🔥 Streaks
  - 📊 Data/Statistics

### 22. **Known Limitations & Platform Differences**

**Android**:
- Full functionality available
- Usage tracking works perfectly
- Background services fully functional
- All permissions available

**iOS**:
- No usage tracking (iOS doesn't provide UsageStatsManager)
- UI-only experience
- Notifications work
- No native module integration

### 23. **Future Enhancement Areas** (Potential)

Based on the codebase structure, areas prepared for enhancement:
- Custom tracked app selection (infrastructure exists)
- Historical data beyond 7 days (native module supports it)
- Export usage data
- Social features (compare with friends)
- Screen time categories beyond social media
- Machine learning usage prediction
- Customizable notification messages
- Widget support
- iOS screen time integration (if Apple opens API)

---

## Technical Debt & Code Quality Notes

- Multiple background service implementations (layers provide redundancy)
- Some duplicated permission checking logic across components
- Large screen files (1000+ lines) could be split into smaller components
- Native module uses both Java and Kotlin (mixed languages)
- Some hardcoded strings could be moved to constants
- Toast library used alongside custom notification system
- AsyncStorage could be migrated to newer storage solutions

---

## Build & Deployment

**Development Build**:
```bash
npm install
npx expo run:android  # Build with native modules
```

**Production Build**:
- Uses EAS Build
- Project ID: `6b79f398-6b84-45ec-9b5b-cb104a37b944`
- Configuration in `eas.json`

**Required Setup**:
1. Android Studio for native module compilation
2. Expo CLI
3. Node.js 14+
4. Expo Dev Client for development
5. Physical Android device recommended (usage tracking)

---

## Configuration Files

**app.json**: Expo app configuration, permissions, plugins
**package.json**: Dependencies and scripts
**eas.json**: EAS Build configuration
**android/app/build.gradle**: Android build settings
**android/gradle.properties**: Gradle properties

---

This documentation covers every aspect of the BrainBuddy application from user-facing features to low-level implementation details. The app is a sophisticated digital wellness tool with native Android integration, intelligent notification systems, comprehensive background processing, and beautiful UI/UX.
