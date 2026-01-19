import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../data/datasources/local/storage_service.dart';
import '../core/constants/app_constants.dart';

/// Notification service for handling all app notifications
class NotificationService {
  static NotificationService? _instance;
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  DateTime? _lastNotificationTime;
  bool _notificationInProgress = false;

  NotificationService._();

  static NotificationService get instance {
    _instance ??= NotificationService._();
    return _instance!;
  }

  /// Initialize notification service
  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    await _createNotificationChannels();
    _initialized = true;
  }

  /// Create Android notification channels
  Future<void> _createNotificationChannels() async {
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      // Usage Milestones Channel
      await androidPlugin.createNotificationChannel(
        AndroidNotificationChannel(
          'brainbuddy-milestones',
          'Usage Milestones',
          description: 'Notifications for usage milestones',
          importance: Importance.high,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 250, 250, 250]),
        ),
      );

      // Brain Health Alerts Channel
      await androidPlugin.createNotificationChannel(
        AndroidNotificationChannel(
          'brainbuddy-health',
          'Brain Health Alerts',
          description: 'Critical brain health alerts',
          importance: Importance.max,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 500, 250, 500]),
        ),
      );

      // Streak Updates Channel
      await androidPlugin.createNotificationChannel(
        AndroidNotificationChannel(
          'brainbuddy-streaks',
          'Streak Updates',
          description: 'Streak achievements and updates',
          importance: Importance.defaultImportance,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 250, 250, 250]),
        ),
      );

      // Daily Motivation Channel
      await androidPlugin.createNotificationChannel(
        AndroidNotificationChannel(
          'brainbuddy-motivation',
          'Daily Motivation',
          description: 'Daily motivational messages',
          importance: Importance.low,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 250]),
        ),
      );
    }
  }

  /// Handle notification tap
  void _onNotificationTap(NotificationResponse response) {
    // Handle notification tap - navigate to appropriate screen
    print('Notification tapped: ${response.payload}');
  }

  /// Request notification permission
  Future<bool> requestPermission() async {
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      final granted = await androidPlugin.requestNotificationsPermission();
      return granted ?? false;
    }

    return true;
  }

  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    final storage = StorageService.instance;
    return await storage.getNotificationsEnabled();
  }

  /// Send brain health notification based on usage
  Future<bool> sendBrainHealthNotification(
    int usageMinutes,
    int limitMinutes,
  ) async {
    // Check if notifications are enabled
    if (!await areNotificationsEnabled()) return false;

    // Check mutex
    if (_notificationInProgress) {
      print('Notification already in progress');
      return false;
    }

    // Check cooldown
    if (_lastNotificationTime != null) {
      final elapsed = DateTime.now().difference(_lastNotificationTime!);
      if (elapsed < AppConstants.notificationCooldown) {
        print('Notification cooldown active');
        return false;
      }
    }

    _notificationInProgress = true;

    try {
      final percentage = (usageMinutes / limitMinutes) * 100;
      final message = _getBrainHealthMessage(
        usageMinutes,
        limitMinutes,
        percentage,
      );
      final title = _getBrainHealthTitle(percentage);

      await _showNotification(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: title,
        body: message,
        channelId:
            percentage >= 75 ? 'brainbuddy-health' : 'brainbuddy-milestones',
        payload: 'brain_health',
      );

      _lastNotificationTime = DateTime.now();
      return true;
    } finally {
      _notificationInProgress = false;
    }
  }

  /// Get brain health title based on percentage
  String _getBrainHealthTitle(double percentage) {
    if (percentage <= 25) return '🌟 Brain Status: Peak Performance!';
    if (percentage <= 50) return '💛 Brain Status: Caution Advised';
    if (percentage <= 75) return '🟠 Brain Status: Mental Fatigue';
    if (percentage <= 100) return '🔴 Brain Status: Danger Zone';
    return '💀 Brain Status: CRITICAL OVERLOAD';
  }

  /// Get brain health message based on percentage
  String _getBrainHealthMessage(int usage, int limit, double percentage) {
    final random = Random();

    // Positive/Rewarding messages for low usage
    if (percentage <= 25) {
      final messages = [
        '✨ Outstanding! Only $usage min used. Your brain is thriving! Keep this beautiful discipline!',
        '🏆 Champion mentality! $usage/$limit min — you\'re proving you\'re stronger than these apps!',
        '🧠 Your brain is thanking you! Just $usage min today. This is how winners operate!',
        '💪 Incredible self-control! $usage min — you\'re building the life you deserve!',
        '🌅 You\'re free! Only $usage min wasted. More time for real life, real connections!',
      ];
      return messages[random.nextInt(messages.length)];
    }

    // Cautionary messages (50%)
    if (percentage <= 50) {
      final messages = [
        '⚠️ Halfway there at $usage min. Remember: every minute scrolling is a minute stolen from your dreams.',
        '🤔 $usage/$limit min used. Ask yourself: Is this app making you happier or just more addicted?',
        '⏰ You\'ve spent $usage min. That\'s time you\'ll never get back. Is it worth it?',
        '📱 $usage min already. These billion-dollar companies profit from your attention. Don\'t let them win.',
        '🎯 $usage/$limit min. You set a limit for a reason. Your past self was trying to protect you.',
      ];
      return messages[random.nextInt(messages.length)];
    }

    // Guilt messages (75%)
    if (percentage <= 75) {
      final messages = [
        '😔 $usage min wasted on empty content. What could you have created in that time?',
        '💔 $usage/$limit min gone. Your relationships, hobbies, and goals are waiting. They miss you.',
        '🪞 $usage min of mindless scrolling. Look in the mirror — is this the person you want to be?',
        '⌛ $usage min sacrificed to algorithms designed to exploit you. You\'re better than this.',
        '🚨 $usage/$limit min. Your brain is tired of fake dopamine. Give it something real.',
      ];
      return messages[random.nextInt(messages.length)];
    }

    // Strong guilt messages (100%)
    if (percentage <= 100) {
      final messages = [
        '🛑 LIMIT HIT! $usage min burned. Every extra second is actively harming your mental health.',
        '😢 $usage/$limit min. You promised yourself you\'d stop. Why do you keep breaking that promise?',
        '💀 $usage min gone forever. These apps don\'t care about you — they just want your attention.',
        '🆘 LIMIT REACHED at $usage min. Your brain is begging you to stop. Please listen.',
        '⛔ $usage/$limit min. The guilt you feel? That\'s your conscience. It\'s trying to save you.',
      ];
      return messages[random.nextInt(messages.length)];
    }

    // Critical/emergency messages (over 100%)
    final overBy = usage - limit;
    final messages = [
      '🚨 EMERGENCY! $overBy min OVER limit! You\'re in addiction territory. Put the phone DOWN.',
      '💀 CRITICAL: $usage min ($overBy over limit)! You\'re actively damaging your brain\'s reward system!',
      '😭 $overBy min past your limit. How will you explain this wasted time to your future self?',
      '⚡ DANGER! $usage min! Your dopamine receptors are fried. This is self-harm. STOP NOW.',
      '🆘 $overBy min over! You\'re choosing a screen over your life. Is this really who you are?',
      '❌ $usage min wasted. That\'s $overBy min of your life you\'ve thrown away. It\'s not too late to stop.',
    ];
    return messages[random.nextInt(messages.length)];
  }

  /// Send encouraging notification for staying under limit
  Future<void> sendEncouragingNotification(int currentStreak) async {
    if (!await areNotificationsEnabled()) return;

    final random = Random();
    final messages = currentStreak > 0
        ? [
            '🔥 $currentStreak day streak! Your brain is healing. Keep going, warrior!',
            '💪 Day $currentStreak of freedom! You\'re breaking the chains of digital addiction!',
            '🌟 $currentStreak days strong! Your focus and clarity are returning!',
            '🏆 Streak: $currentStreak days! You\'re proving you\'re stronger than the algorithm!',
          ]
        : [
            '🌅 Great morning! Start fresh today. Your brain deserves a break from screens.',
            '💚 New day, new opportunity! Keep your usage low and feel the difference.',
            '🧘 Remember: Less scrolling = More living. You\'ve got this!',
            '✨ Today is your day! Show those apps who\'s really in control.',
          ];

    await _showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: currentStreak > 0 ? '🔥 Streak Update!' : '🌅 Daily Reminder',
      body: messages[random.nextInt(messages.length)],
      channelId: 'brainbuddy-motivation',
      payload: 'encouragement',
    );
  }

  /// Send streak notification
  Future<void> sendStreakNotification({
    required String title,
    required String body,
  }) async {
    if (!await areNotificationsEnabled()) return;

    await _showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      channelId: 'brainbuddy-streaks',
      payload: 'streak',
    );
  }

  /// Send milestone notification
  Future<void> sendMilestoneNotification({
    required String title,
    required String body,
  }) async {
    if (!await areNotificationsEnabled()) return;

    await _showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      channelId: 'brainbuddy-milestones',
      payload: 'milestone',
    );
  }

  /// Schedule daily motivation notification
  Future<void> scheduleDailyMotivation() async {
    if (!await areNotificationsEnabled()) return;

    // Cancel existing daily motivation
    await _notifications.cancel(999);

    // Schedule for 9 AM
    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, 9, 0, 0);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      999,
      '🌅 Good Morning!',
      'Start your day with intention. BrainBuddy is here to help you stay balanced.',
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'brainbuddy-motivation',
          'Daily Motivation',
          importance: Importance.low,
          priority: Priority.low,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Show notification
  Future<void> _showNotification({
    required int id,
    required String title,
    required String body,
    required String channelId,
    String? payload,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelId
          .replaceAll('brainbuddy-', '')
          .replaceAll('-', ' ')
          .toUpperCase(),
      importance:
          channelId == 'brainbuddy-health' ? Importance.max : Importance.high,
      priority: channelId == 'brainbuddy-health' ? Priority.max : Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _notifications.show(
      id,
      title,
      body,
      NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: payload,
    );
  }

  /// Send test notification
  Future<void> sendTestNotification() async {
    await _showNotification(
      id: 0,
      title: '🧪 Test Notification',
      body: 'BrainBuddy notifications are working!',
      channelId: 'brainbuddy-milestones',
      payload: 'test',
    );
  }

  /// Cancel all notifications
  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
}
