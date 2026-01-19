import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/app_constants.dart';

/// Card displaying streak statistics
class StreakCard extends StatelessWidget {
  final int currentStreak;
  final int bestStreak;
  final VoidCallback? onTap;

  // Streak theme colors
  static const Color streakOrange = Color(0xFFF97316);
  static const Color streakYellow = Color(0xFFFBBF24);

  const StreakCard({
    super.key,
    required this.currentStreak,
    required this.bestStreak,
    this.onTap,
  });

  IconData get _streakIcon {
    if (currentStreak >= 30) return Icons.emoji_events; // Trophy
    if (currentStreak >= 7) return Icons.bolt; // Lightning bolt
    if (currentStreak >= 3) return Icons.local_fire_department; // Fire
    return Icons.whatshot; // Starting fire
  }

  String get _streakMessage {
    if (currentStreak == 0) return 'Break free from screen addiction today!';
    if (currentStreak >= 30)
      return 'One month of mental freedom! You\'re unstoppable!';
    if (currentStreak >= 7)
      return 'A week of taking control! Your brain is healing!';
    if (currentStreak >= 3)
      return 'You\'re building discipline! Keep fighting the addiction!';
    return 'Good start! Don\'t let these apps win!';
  }

  int get _nextMilestone {
    for (final milestone in AppConstants.streakMilestones) {
      if (currentStreak < milestone) return milestone;
    }
    return currentStreak + 7;
  }

  double get _progressToMilestone {
    final previousMilestone = AppConstants.streakMilestones
        .where((m) => m <= currentStreak)
        .fold(0, (a, b) => b > a ? b : a);
    final range = _nextMilestone - previousMilestone;
    if (range == 0) return 1.0;
    return ((currentStreak - previousMilestone) / range).clamp(0.0, 1.0);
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
                      gradient: LinearGradient(
                        colors: [
                          streakOrange.withValues(alpha: 0.2),
                          streakYellow.withValues(alpha: 0.2),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _streakIcon,
                      color: streakOrange,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Streak',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '$currentStreak',
                              style: Theme.of(context)
                                  .textTheme
                                  .displayMedium
                                  ?.copyWith(
                                    color: streakOrange,
                                  ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              currentStreak == 1 ? 'day' : 'days',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.color,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Best',
                          style: Theme.of(context).textTheme.labelSmall),
                      Row(
                        children: [
                          Text(
                            '$bestStreak',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: AppColors.primaryIndigo,
                                ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.emoji_events,
                            color: AppColors.primaryIndigo,
                            size: 18,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Next milestone: $_nextMilestone days',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(
                        '${(_progressToMilestone * 100).toInt()}%',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: streakOrange,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _progressToMilestone,
                      backgroundColor: Theme.of(context).dividerColor,
                      valueColor: const AlwaysStoppedAnimation(streakOrange),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.gray700
                      : AppColors.gray100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      color: streakOrange,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _streakMessage,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
