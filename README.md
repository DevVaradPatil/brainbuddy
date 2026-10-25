# BrainBuddy

**Your digital wellness companion.** BrainBuddy is an Android app that tracks how long you spend
in "brain rot" apps (Instagram, YouTube, TikTok and others) and shows the result as an animated
brain that gets sicker the closer you get to your daily limit.

## Features

- **Real usage tracking.** A native Kotlin module reads Android's `UsageStatsManager` to measure
  foreground time per app. No estimates.
- **Animated brain.** A Lottie brain with particle effects whose colour and motion change with your
  share of the daily limit, from healthy to critical.
- **Daily limit.** Default 2 hours, adjustable in 5-minute steps up to 12 hours.
- **Streaks.** Count of days you stayed under the limit, your best streak, and milestone celebrations
  at 7, 14, 21, 30, 60, 90, 180 and 365 days.
- **Smart notifications** at 25 / 50 / 75 / 90 / 100 / 125 / 150% of the limit, with a cooldown so
  they don't spam you, and encouragement on low-usage days.
- **Background checks** every 15 minutes via WorkManager, even when the app is closed.
- **Usage breakdown** with charts and a top-apps list.
- **Light and dark themes.**

Tracked apps: Instagram, YouTube, TikTok, Snapchat, Facebook, Messenger, Reddit, Netflix, Spotify
and Pinterest (see `lib/core/constants/tracked_apps.dart`).

## Tech stack

- Flutter + Dart, `provider` for state
- Kotlin platform channel → `UsageStatsManager` (`android/app/src/main/kotlin/.../MainActivity.kt`)
- `workmanager`, `flutter_local_notifications`, `timezone`
- `fl_chart`, `lottie`, `google_fonts`, `lucide_icons`
- `shared_preferences` for local storage. Everything stays on the device.

## Project structure

```
lib/
  core/            constants, theme, utils
  data/
    datasources/   local storage + native usage-stats channel
    models/        app usage, daily usage, streaks, settings
  presentation/    screens (home, usage, settings, login) and widgets (brain animation, cards)
  services/        background checks, notifications, permissions, streaks
```

## Getting started

```bash
flutter pub get
flutter run        # on a real Android device
```

On first launch the app asks for two permissions:

1. **Usage access.** It opens Android's Usage Access settings, where you enable BrainBuddy.
2. **Notifications.**

Usage tracking is Android-only. The UI runs on iOS, but iOS has no equivalent usage API.

## Background

BrainBuddy started as a React Native + Expo app and was migrated to Flutter.
`PROJECT_DOCUMENTATION.md` describes the original React Native version.
