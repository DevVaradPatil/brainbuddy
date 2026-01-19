import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/tracked_apps.dart';
import '../../core/theme/text_styles.dart';
import '../../core/utils/time_formatter.dart';
import '../../data/datasources/local/storage_service.dart';
import '../../data/datasources/native/usage_stats_module.dart';
import '../../data/models/daily_usage.dart';
import '../../services/permission_service.dart';

/// Usage analytics screen with charts
class UsageScreen extends StatefulWidget {
  const UsageScreen({super.key});

  @override
  State<UsageScreen> createState() => _UsageScreenState();
}

class _UsageScreenState extends State<UsageScreen> with WidgetsBindingObserver {
  bool _isLoading = true;
  bool _hasPermission = false;
  int _todayUsage = 0;
  int _dailyLimit = 120;
  int _yesterdayUsage = 0;
  List<DailyUsage> _weeklyData = [];
  String _weeklyMostUsedApp = '';
  String _todayMostUsedApp = '';
  int _weeklyAverage = 0;
  int _weeklyTotal = 0;
  int _touchedIndex = -1;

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

      _dailyLimit = await storage.getDailyLimit();
      _hasPermission = await permissionService.hasUsageStatsPermission();

      if (_hasPermission && Platform.isAndroid) {
        final usageModule = UsageStatsModule.instance;

        // Get today's usage
        final todayUsage = await usageModule.getTodayUsage();
        _todayUsage = todayUsage['totalTime'] ?? 0;

        // Get today's most used app
        final todayApps = todayUsage['apps'] as List<dynamic>? ?? [];
        if (todayApps.isNotEmpty) {
          _todayMostUsedApp = todayApps.first.toString();
        }

        // Get weekly data
        _weeklyData = await usageModule.getWeeklyUsage();

        // Calculate statistics
        _calculateWeeklyStats();
      }
    } catch (e) {
      debugPrint('Error loading usage data: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _calculateWeeklyStats() {
    if (_weeklyData.isEmpty) return;

    // Yesterday's usage (index 5 in 7-day array, where 6 is today)
    if (_weeklyData.length >= 2) {
      _yesterdayUsage = _weeklyData[_weeklyData.length - 2].totalMinutes;
    }

    // Weekly total and average
    _weeklyTotal = _weeklyData.fold(0, (sum, day) => sum + day.totalMinutes);
    _weeklyAverage =
        _weeklyData.isNotEmpty ? _weeklyTotal ~/ _weeklyData.length : 0;

    // Weekly most used app
    final appTotals = <String, int>{};
    for (final day in _weeklyData) {
      for (final app in day.topApps) {
        appTotals[app.packageName] =
            (appTotals[app.packageName] ?? 0) + app.timeInMinutes;
      }
    }

    if (appTotals.isNotEmpty) {
      final mostUsed = appTotals.entries.reduce(
        (a, b) => a.value > b.value ? a : b,
      );
      _weeklyMostUsedApp = TrackedApps.getDisplayName(mostUsed.key);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Usage Analytics')),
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

    if (_weeklyData.isEmpty) {
      return _buildEmptyState();
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Today's Stats Card
          _buildTodayCard(),
          const SizedBox(height: 20),

          // Weekly Chart
          Text('Weekly Overview',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          _buildWeeklyChart(),
          const SizedBox(height: 20),

          // Weekly Statistics
          _buildWeeklyStatsCard(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildTodayCard() {
    final percentage = (_todayUsage / _dailyLimit) * 100;
    final comparison = _yesterdayUsage > 0
        ? ((_todayUsage - _yesterdayUsage) / _yesterdayUsage * 100).round()
        : 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryIndigo, AppColors.accentPurple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryIndigo.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today, color: Colors.white70, size: 18),
              const SizedBox(width: 8),
              Text(
                'Today',
                style: AppTextStyles.labelLarge.copyWith(color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                TimeFormatter.formatMinutes(_todayUsage),
                style: AppTextStyles.usageTime.copyWith(color: Colors.white),
              ),
              const SizedBox(width: 12),
              if (_yesterdayUsage > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        comparison >= 0
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        color: comparison >= 0
                            ? AppColors.warningYellow
                            : AppColors.successGreen,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${comparison.abs()}%',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${percentage.round()}% of daily limit wasted',
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
          ),
          if (_todayMostUsedApp.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  TrackedApps.getIcon(_todayMostUsedApp),
                  color: Colors.white70,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  'Biggest time thief: ${TrackedApps.getDisplayName(_todayMostUsedApp)}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white70,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWeeklyChart() {
    if (_weeklyData.isEmpty) return const SizedBox.shrink();

    final maxValue = _weeklyData
        .map((d) => d.totalMinutes)
        .reduce((a, b) => a > b ? a : b)
        .toDouble();

    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxValue * 1.2,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) =>
                  Theme.of(context).brightness == Brightness.dark
                      ? AppColors.gray200
                      : AppColors.gray800,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final day = _weeklyData[groupIndex];
                return BarTooltipItem(
                  '${TimeFormatter.getDayName(day.date)}\n${TimeFormatter.formatMinutes(day.totalMinutes)}',
                  Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.black
                              : Colors.white) ??
                      const TextStyle(),
                );
              },
            ),
            touchCallback: (FlTouchEvent event, barTouchResponse) {
              setState(() {
                if (!event.isInterestedForInteractions ||
                    barTouchResponse == null ||
                    barTouchResponse.spot == null) {
                  _touchedIndex = -1;
                  return;
                }
                _touchedIndex = barTouchResponse.spot!.touchedBarGroupIndex;
              });
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= _weeklyData.length) {
                    return const SizedBox.shrink();
                  }
                  final day = _weeklyData[value.toInt()];
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      TimeFormatter.getDayName(day.date),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const SizedBox.shrink();
                  return Text(
                    TimeFormatter.formatMinutes(value.toInt()),
                    style: Theme.of(context).textTheme.labelSmall,
                  );
                },
              ),
            ),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxValue / 4,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Theme.of(context).dividerColor,
              strokeWidth: 1,
              dashArray: [5, 5],
            ),
          ),
          barGroups: _weeklyData.asMap().entries.map((entry) {
            final index = entry.key;
            final day = entry.value;
            final percentage = (_dailyLimit > 0)
                ? (day.totalMinutes / _dailyLimit) * 100
                : 0.0;

            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: day.totalMinutes.toDouble(),
                  color: _touchedIndex == index
                      ? AppColors.primaryIndigo
                      : AppColors.getUsageColor(percentage),
                  width: 28,
                  borderRadius: BorderRadius.circular(6),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: maxValue * 1.1,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.gray800
                        : AppColors.gray100,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildWeeklyStatsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('This Week', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  icon: Icons.access_time,
                  label: 'Total',
                  value: TimeFormatter.formatMinutes(_weeklyTotal),
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.trending_up,
                  label: 'Daily Avg',
                  value: TimeFormatter.formatMinutes(_weeklyAverage),
                ),
              ),
            ],
          ),
          if (_weeklyMostUsedApp.isNotEmpty) ...[
            const Divider(height: 32),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryIndigo.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.star,
                    color: AppColors.primaryIndigo,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Most Used App',
                        style: Theme.of(context).textTheme.labelMedium),
                    Text(_weeklyMostUsedApp,
                        style: Theme.of(context).textTheme.titleSmall),
                  ],
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Theme.of(context).iconTheme.color),
            const SizedBox(width: 6),
            Text(label, style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.headlineSmall),
      ],
    );
  }

  Widget _buildPermissionRequest() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.analytics_outlined, size: 80, color: AppColors.gray400),
            const SizedBox(height: 24),
            Text(
              'Permission Required',
              style: AppTextStyles.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Grant usage access permission to see your analytics.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.gray600,
              ),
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
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hourglass_empty, size: 80, color: AppColors.gray400),
            const SizedBox(height: 24),
            Text(
              'No Data Yet',
              style: AppTextStyles.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Start using tracked apps to see your analytics here.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.gray600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
