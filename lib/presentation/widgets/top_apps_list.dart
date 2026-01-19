import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/tracked_apps.dart';
import '../../core/utils/time_formatter.dart';
import '../../data/models/app_usage.dart';

/// List widget showing top used apps
class TopAppsList extends StatelessWidget {
  final List<AppUsage> apps;
  final int maxApps;
  final bool showRanking;

  const TopAppsList({
    super.key,
    required this.apps,
    this.maxApps = 5,
    this.showRanking = true,
  });

  @override
  Widget build(BuildContext context) {
    if (apps.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(Icons.smartphone, size: 48, color: AppColors.gray400),
            const SizedBox(height: 12),
            Text(
              'No app usage data yet',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.gray500,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Usage will appear here once tracked',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.gray400),
            ),
          ],
        ),
      );
    }

    final displayApps = apps.take(maxApps).toList();
    final maxUsage =
        displayApps.isNotEmpty ? displayApps.first.timeInMinutes : 1;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bar_chart, color: AppColors.primaryIndigo, size: 20),
                const SizedBox(width: 8),
                Text('Top Apps Today',
                    style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 16),
            ...displayApps.asMap().entries.map((entry) {
              final index = entry.key;
              final app = entry.value;
              return _buildAppRow(context, app, index, maxUsage);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildAppRow(
      BuildContext context, AppUsage app, int index, int maxUsage) {
    final trackedApp = TrackedApps.getApp(app.packageName);
    final appColor = trackedApp?.color ?? AppColors.gray600;
    final progress = maxUsage > 0 ? app.timeInMinutes / maxUsage : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          if (showRanking) ...[
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: _getRankColor(index).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: _getRankColor(index),
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: appColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Icon(
                trackedApp?.icon ?? Icons.apps,
                color: appColor,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      app.displayName,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    Text(
                      TimeFormatter.formatMinutes(app.timeInMinutes),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: appColor,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: AppColors.gray200,
                    valueColor: AlwaysStoppedAnimation(appColor),
                    minHeight: 4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getRankColor(int index) {
    switch (index) {
      case 0:
        return const Color(0xFFFFD700); // Gold
      case 1:
        return const Color(0xFFC0C0C0); // Silver
      case 2:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return AppColors.gray500;
    }
  }
}
