import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../core/utils/time_formatter.dart';

/// Card displaying current usage statistics
class UsageCard extends StatelessWidget {
  final int usageMinutes;
  final int limitMinutes;
  final VoidCallback? onTap;

  const UsageCard({
    super.key,
    required this.usageMinutes,
    required this.limitMinutes,
    this.onTap,
  });

  double get _percentage {
    if (limitMinutes == 0) return 0;
    return (usageMinutes / limitMinutes).clamp(0.0, 1.0);
  }

  Color get _progressColor {
    if (_percentage <= 0.5) return AppColors.healthGreen;
    if (_percentage <= 0.75) return AppColors.healthYellow;
    if (_percentage <= 1.0) return AppColors.healthOrange;
    return AppColors.healthRed;
  }

  String get _statusText {
    final remaining = limitMinutes - usageMinutes;
    if (remaining <= 0) {
      return 'Limit exceeded by ${TimeFormatter.formatMinutes(-remaining)}';
    }
    return '${TimeFormatter.formatMinutes(remaining)} remaining';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _progressColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.timer, color: _progressColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Today's Usage",
                            style: Theme.of(context).textTheme.labelMedium),
                        const SizedBox(height: 4),
                        Text(
                          TimeFormatter.formatMinutes(usageMinutes),
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                color: _progressColor,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Limit',
                          style: Theme.of(context).textTheme.labelSmall),
                      Text(
                        TimeFormatter.formatMinutes(limitMinutes),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _percentage,
                  backgroundColor: Theme.of(context).dividerColor,
                  valueColor: AlwaysStoppedAnimation(_progressColor),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 12),
              // Status text
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _statusText,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: usageMinutes >= limitMinutes
                              ? AppColors.healthRed
                              : Theme.of(context).textTheme.bodySmall?.color,
                        ),
                  ),
                  Text(
                    '${(_percentage * 100).toInt()}%',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: _progressColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
