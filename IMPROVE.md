# BrainBuddy - Improvement & Feature Roadmap

This document outlines suggested improvements for the BrainBuddy codebase, focusing on architecture, code quality, UI/UX, and potential new features.

## 1. Architecture & Code Quality

### State Management Separation
- **Current:** Business logic (data fetching, permission checks) is tightly coupled with UI widgets using `setState` in `HomeScreen` and `SettingsScreen`.
- **Improvement:** Adopt a **ViewModel** (using `Provider` or `Riverpod`) or **BLoC** pattern.
  - Create `HomeViewModel` to handle `_loadData`, usage fetching, and permission states.
  - Create `SettingsViewModel` to handle preferences and valid daily limit logic.
  - This makes the code testable and the UI purely reactive.

### Dependency Injection (DI)
- **Current:** Services access singleton instances directly (e.g., `StorageService.instance`).
- **Improvement:** Use a DI container like `get_it` or rely on `Provider` for injection.
  - Allows mocking services easily during unit tests.
  - Removes tight coupling between consumers and service implementations.

### Repository Pattern
- **Current:** UI calls `UsageStatsModule` (Data Source) directly.
- **Improvement:** Introduce a `UsageRepository`.
  - The repository should coordinate between `UsageStatsModule` (native data) and `StorageService` (local prefs).
  - It can handle caching strategies (e.g., don't fetch from native if fetched recently).

### Error Handling
- **Current:** `try-catch` blocks print errors to console (`debugPrint`) without user feedback.
- **Improvement:** 
  - Define custom `Failure` classes (e.g., `PermissionFailure`, `DataLoadFailure`).
  - Propagate errors to the UI to show `SnackBars` or "Retry" buttons.

### Internationalization (l10n)
- **Current:** Text strings (e.g., 'Hello', 'Warning: You\'re wasting precious mental energy') are hardcoded.
- **Improvement:** proper l10n using `flutter_localizations` and `.arb` files. This allows for multi-language support and cleaner code.

## 2. UI/UX Improvements

### Loading Experience
- **Current:** Shows a generic `CircularProgressIndicator` which hides the entire content.
- **Improvement:** Implement **Skeleton Loaders** (shimmer effect) that mimic the layout of cards (`UsageCard`, `StreakCard`). This feels faster and less jarring.

### Feedback Mechanisms
- **Current:** Updates (like saving limit) show a simple SnackBar.
- **Improvement:** 
  - Add success/error animations.
  - Add haptic feedback when changing slider values or completing a goal.

### Responsiveness
- **Current:** Orientation is locked to portrait.
- **Improvement:** Ensure layouts are adaptive.
  - Use `LayoutBuilder` to adjust grid counts or font sizes on tablets.
  - Support landscape mode if beneficial for charts.

### Accessibility
- **Current:** Standard widgets.
- **Improvement:** Add `Semantics` widgets to key elements (charts, custom buttons) to ensure screen readers can describe the usage stats properly.

## 3. Reusability & Refactoring

### Extract Widgets
- **Observation:** `SettingsScreen` contains a large `showModalBottomSheet` builder with slider logic.
- **Action:** Extract this into a standalone widget, e.g., `DailyLimitPickerSheet`.
- **Action:** detailed list items in `TopAppsList` or setting rows can be generic `InfoTile` widgets.

### Constants Management
- **Observation:** Some logic uses raw numbers (e.g., `120` for default limit).
- **Action:** Ensure all defaults and configuration values are in a config file, making it easier to tweak the "game balance".

## 4. New Feature Ideas

### 📊 Advanced Analytics
- **Weekly/Monthly Reports:** The native module has `getWeeklyUsage`. Create a new tab or screen to visualize trends over time using bar charts or heatmaps.
- **Category Breakdown:** Group apps by category (Social, Productivity, Entertainment) to see where time goes.

### 🛡️ App Whitelisting / Categories
- **Problem:** Reading a book app counts as "screen time" but might be considered "good".
- **Feature:** Allow users to mark specific apps as "Productive" or "ignored" so they don't count towards the brain drain limit.

### 🧘 Focus Mode
- **Feature:** A "Deep Work" button that helps block distracting apps for a set period (requires significant native permission handling).

### 🏆 Gamification
- **Badges:** Award badges for 3-day, 7-day, 30-day streaks.
- **Levels:** "Brain Level" that increases as you maintain healthy habits.

### 📤 Data Export
- **Feature:** Allow users to export their usage history to CSV or JSON for personal analysis.

## 5. Testing Strategy

- **Unit Tests:** Write tests for `StreakService` logic (edge cases for dates) and `StorageService`.
- **Widget Tests:** Ensure `HomeScreen` renders correct states (loading, error, permission denied).
- **Integration Tests:** Test the flow of resetting streaks or changing daily limits.
