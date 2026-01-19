import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/utils/time_formatter.dart';
import '../../data/datasources/local/storage_service.dart';
import '../../data/models/streak_record.dart';
import '../../services/permission_service.dart';
import '../../services/streak_service.dart';
import '../../services/notification_service.dart';

/// Settings screen
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  int _dailyLimitMinutes = 120;
  bool _notificationsEnabled = true;
  bool _hasUsagePermission = false;
  bool _hasNotificationPermission = false;
  StreakStats? _streakStats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSettings();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermissions();
    }
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);

    try {
      final storage = StorageService.instance;

      _dailyLimitMinutes = await storage.getDailyLimit();
      _notificationsEnabled = await storage.getNotificationsEnabled();

      await _checkPermissions();

      _streakStats = await StreakService.instance.getStreakStats();
    } catch (e) {
      debugPrint('Error loading settings: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _checkPermissions() async {
    final permissionService = PermissionService.instance;
    final hasUsage = await permissionService.hasUsageStatsPermission();
    final hasNotification = await permissionService.hasNotificationPermission();

    if (mounted) {
      setState(() {
        _hasUsagePermission = hasUsage;
        _hasNotificationPermission = hasNotification;
      });
    }
  }

  void _showDailyLimitPicker() {
    int hours = _dailyLimitMinutes ~/ 60;
    int minutes = _dailyLimitMinutes % 60;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.gray300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Text('Set Daily Limit', style: AppTextStyles.headlineMedium),
              const SizedBox(height: 24),
              Text(
                TimeFormatter.formatHoursMinutes(hours, minutes),
                style: AppTextStyles.displayLarge.copyWith(
                  color: AppColors.primaryIndigo,
                ),
              ),
              const SizedBox(height: 32),
              // Hours slider
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hours', style: AppTextStyles.labelLarge),
                  Slider(
                    value: hours.toDouble(),
                    min: 0,
                    max: AppConstants.maxDailyLimitHours.toDouble(),
                    divisions: AppConstants.maxDailyLimitHours,
                    label: '$hours h',
                    onChanged: (value) {
                      setModalState(() => hours = value.toInt());
                    },
                  ),
                ],
              ),
              // Minutes slider
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Minutes', style: AppTextStyles.labelLarge),
                  Slider(
                    value: minutes.toDouble(),
                    min: 0,
                    max: 55,
                    divisions: 11,
                    label: '$minutes m',
                    onChanged: (value) {
                      setModalState(() => minutes = value.toInt());
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final newLimit = (hours * 60) + minutes;
                        if (newLimit > 0) {
                          await StorageService.instance.setDailyLimit(newLimit);
                          setState(() => _dailyLimitMinutes = newLimit);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Daily limit updated'),
                            ),
                          );
                        }
                      },
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showResetStreakDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Streak?'),
        content: const Text(
          'This will reset your current streak to 0. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.dangerRed,
            ),
            onPressed: () async {
              await StreakService.instance.resetStreak();
              Navigator.pop(context);
              _loadSettings();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Streak has been reset')),
              );
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _showResetSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset to Defaults?'),
        content: const Text(
          'This will reset your daily limit to 2 hours and enable notifications.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await StorageService.instance.resetToDefaults();
              Navigator.pop(context);
              _loadSettings();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings reset to defaults')),
              );
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Appearance Section
                _buildSectionTitle('Appearance'),
                _buildSettingsCard(
                  icon: Icons.brightness_6,
                  title: 'Theme',
                  subtitle: _getThemeName(themeProvider.themeMode),
                  onTap: () => _showThemePicker(context, themeProvider),
                ),
                const SizedBox(height: 24),

                // Daily Limit Section
                _buildSectionTitle('Usage Limit'),
                _buildSettingsCard(
                  icon: Icons.timer,
                  title: 'Daily Usage Limit',
                  subtitle: TimeFormatter.formatMinutes(_dailyLimitMinutes),
                  trailing: const Icon(
                    Icons.edit,
                    color: AppColors.primaryIndigo,
                  ),
                  onTap: _showDailyLimitPicker,
                ),
                const SizedBox(height: 24),

                // Permissions Section
                _buildSectionTitle('Permissions'),
                if (Platform.isAndroid)
                  _buildSettingsCard(
                    icon: Icons.shield,
                    title: 'Usage Access',
                    subtitle: _hasUsagePermission ? 'Granted' : 'Not granted',
                    trailing: _hasUsagePermission
                        ? const Icon(
                            Icons.check_circle,
                            color: AppColors.successGreen,
                          )
                        : TextButton(
                            onPressed: () async {
                              await PermissionService.instance
                                  .requestUsageStatsPermission();
                            },
                            child: const Text('Grant'),
                          ),
                  ),
                _buildSettingsCard(
                  icon: Icons.notifications,
                  title: 'Notifications',
                  subtitle: _hasNotificationPermission
                      ? (_notificationsEnabled ? 'Enabled' : 'Disabled')
                      : 'Permission required',
                  trailing: _hasNotificationPermission
                      ? Switch(
                          value: _notificationsEnabled,
                          onChanged: (value) async {
                            await StorageService.instance
                                .setNotificationsEnabled(value);
                            setState(() => _notificationsEnabled = value);
                          },
                        )
                      : TextButton(
                          onPressed: () async {
                            await PermissionService.instance
                                .requestNotificationPermission();
                            await _checkPermissions();
                          },
                          child: const Text('Grant'),
                        ),
                ),
                const SizedBox(height: 24),

                // Streak Section
                _buildSectionTitle('Streaks'),
                if (_streakStats != null) _buildStreakStatsCard(),
                _buildSettingsCard(
                  icon: Icons.refresh,
                  title: 'Reset Streak',
                  subtitle: 'Start fresh',
                  textColor: AppColors.dangerRed,
                  onTap: _showResetStreakDialog,
                ),
                const SizedBox(height: 24),

                // About Section
                _buildSectionTitle('About'),
                _buildSettingsCard(
                  icon: Icons.info,
                  title: 'Version',
                  subtitle: AppConstants.appVersion,
                ),
                _buildSettingsCard(
                  icon: Icons.settings_backup_restore,
                  title: 'Reset to Defaults',
                  subtitle: 'Reset all settings',
                  onTap: _showResetSettingsDialog,
                ),
                const SizedBox(height: 24),

                // Test Section (for debugging)
                _buildSectionTitle('Testing'),
                _buildSettingsCard(
                  icon: Icons.notifications_active,
                  title: 'Test Notification',
                  subtitle: 'Send a test notification',
                  onTap: () async {
                    await NotificationService.instance.sendTestNotification();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Test notification sent')),
                    );
                  },
                ),
                const SizedBox(height: 32),
              ],
            ),
    );
  }

  String _getThemeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'System Default';
      case ThemeMode.light:
        return 'Light Mode';
      case ThemeMode.dark:
        return 'Dark Mode';
    }
  }

  void _showThemePicker(BuildContext context, ThemeProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.gray300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.brightness_auto),
                title: const Text('System Default'),
                trailing: provider.themeMode == ThemeMode.system
                    ? const Icon(Icons.check, color: AppColors.primaryIndigo)
                    : null,
                onTap: () {
                  provider.setThemeMode(ThemeMode.system);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.light_mode),
                title: const Text('Light Mode'),
                trailing: provider.themeMode == ThemeMode.light
                    ? const Icon(Icons.check, color: AppColors.primaryIndigo)
                    : null,
                onTap: () {
                  provider.setThemeMode(ThemeMode.light);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.dark_mode),
                title: const Text('Dark Mode'),
                trailing: provider.themeMode == ThemeMode.dark
                    ? const Icon(Icons.check, color: AppColors.primaryIndigo)
                    : null,
                onTap: () {
                  provider.setThemeMode(ThemeMode.dark);
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  Widget _buildSettingsCard({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color? textColor,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (textColor ?? AppColors.primaryIndigo).withValues(
              alpha: 0.1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: textColor ?? AppColors.primaryIndigo),
        ),
        title: Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(color: textColor),
        ),
        subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }

  Widget _buildBestStatItem(String label, int value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(
              '$value',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.emoji_events,
              size: 18,
              color: Colors.amber,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStreakStatsCard() {
    final stats = _streakStats!;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Current',
                    '${stats.currentStreak} days',
                  ),
                ),
                Expanded(
                  child: _buildBestStatItem(
                    'Best',
                    stats.bestStreak,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Total Streaks',
                    '${stats.totalStreaks}',
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Avg Length',
                    '${stats.averageStreakLength.toStringAsFixed(1)} days',
                  ),
                ),
              ],
            ),
            if (stats.history.isNotEmpty) ...[
              const Divider(height: 32),
              Text(
                'Recent Streaks',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              ...stats.history.reversed.take(5).map(
                    (record) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Text(
                            '${record.length} days',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const Spacer(),
                          Text(
                            '${record.startDate} - ${record.endDate}',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
