import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../data/datasources/local/storage_service.dart';
import '../../data/datasources/native/usage_stats_module.dart';
import '../../data/models/app_usage.dart';
import '../../services/permission_service.dart';
import '../../services/streak_service.dart';
import '../widgets/brain_animation.dart';
import '../widgets/usage_card.dart';
import '../widgets/streak_card.dart';
import '../widgets/top_apps_list.dart';

/// Home screen with brain visualization and stats
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  bool _isLoading = true;
  bool _hasPermission = false;
  int _totalUsageMinutes = 0;
  int _dailyLimitMinutes = 120;
  int _currentStreak = 0;
  int _bestStreak = 0;
  List<AppUsage> _topApps = [];
  String? _userName;
  String? _brainHealthMessage;
  bool _showBrainMessage = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final storage = StorageService.instance;
      final permissionService = PermissionService.instance;

      // Load settings
      _userName = await storage.getUserName();
      _dailyLimitMinutes = await storage.getDailyLimit();

      // Check permission
      _hasPermission = await permissionService.hasUsageStatsPermission();

      if (_hasPermission && Platform.isAndroid) {
        // Load usage data
        final usageModule = UsageStatsModule.instance;
        final usage = await usageModule.getTodayUsage();
        final apps = await usageModule.getAppUsageDetails();

        _totalUsageMinutes = usage['totalTime'] ?? 0;
        _topApps = apps.take(3).toList();
      }

      // Check and update streak based on yesterday's usage
      final streakService = StreakService.instance;
      _currentStreak = await streakService.checkAndUpdateStreak();
      _bestStreak = await streakService.getBestStreak();

      // Update brain health message
      _updateBrainHealthMessage();
    } catch (e) {
      debugPrint('Error loading data: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _updateBrainHealthMessage() {
    final percentage = (_totalUsageMinutes / _dailyLimitMinutes) * 100;

    if (percentage <= 25) {
      _brainHealthMessage =
          'Excellent! Your mind is sharp and focused. This is peak mental health!';
    } else if (percentage <= 50) {
      _brainHealthMessage =
          'Your brain is getting tired. These apps are draining your focus and creativity.';
    } else if (percentage <= 75) {
      _brainHealthMessage =
          'Warning: You\'re wasting precious mental energy. Your brain deserves better than this.';
    } else if (percentage <= 100) {
      _brainHealthMessage =
          'You\'ve exceeded your limit. This much screen time is damaging your cognitive abilities.';
    } else {
      _brainHealthMessage =
          'CRITICAL: Your brain is in digital overload! You\'re harming your mental well-being!';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BrainBuddy'),
        actions: [
          IconButton(onPressed: _loadData, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (!_hasPermission && Platform.isAndroid) {
      return _buildPermissionRequest();
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Welcome message
          if (_userName != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Hello, $_userName!',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),

          // Brain Animation
          BrainAnimation(
            usageMinutes: _totalUsageMinutes,
            limitMinutes: _dailyLimitMinutes,
            healthMessage: _brainHealthMessage,
            showMessage: _showBrainMessage,
            onMessageDismiss: () => setState(() => _showBrainMessage = false),
          ),

          const SizedBox(height: 16),

          // Usage Card
          UsageCard(
            usageMinutes: _totalUsageMinutes,
            limitMinutes: _dailyLimitMinutes,
          ),

          const SizedBox(height: 16),

          // Streak Card
          StreakCard(currentStreak: _currentStreak, bestStreak: _bestStreak),

          const SizedBox(height: 16),

          // Top Apps Section
          TopAppsList(apps: _topApps),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildPermissionRequest() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart, size: 80, color: AppColors.gray400),
            const SizedBox(height: 24),
            Text(
              'Permission Required',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'BrainBuddy needs access to usage statistics to track your app usage and help you build healthier digital habits.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () async {
                await PermissionService.instance.requestUsageStatsPermission();
              },
              icon: const Icon(Icons.settings),
              label: const Text('Grant Permission'),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _loadData,
              child: const Text('I\'ve granted permission'),
            ),
          ],
        ),
      ),
    );
  }
}
