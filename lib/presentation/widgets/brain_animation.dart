import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'dart:math' as math;
import '../../core/constants/colors.dart';
import '../../core/theme/text_styles.dart';

/// Brain health states based on usage percentage
enum BrainHealthState {
  healthy, // 0-50% of limit
  moderate, // 50-75% of limit
  warning, // 75-100% of limit
  critical, // >100% of limit
}

/// Particle for brain health visualization
class HealthParticle {
  Offset position;
  double size;
  double speed;
  double angle;
  Color color;

  HealthParticle({
    required this.position,
    required this.size,
    required this.speed,
    required this.angle,
    required this.color,
  });
}

/// Animated brain visualization widget with enhanced effects
class BrainAnimation extends StatefulWidget {
  final int usageMinutes;
  final int limitMinutes;
  final String? healthMessage;
  final bool showMessage;
  final VoidCallback? onMessageDismiss;

  const BrainAnimation({
    super.key,
    required this.usageMinutes,
    required this.limitMinutes,
    this.healthMessage,
    this.showMessage = true,
    this.onMessageDismiss,
  });

  @override
  State<BrainAnimation> createState() => _BrainAnimationState();
}

class _BrainAnimationState extends State<BrainAnimation>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late AnimationController _particleController;
  late AnimationController _rotationController;

  late Animation<double> _pulseAnimation;

  List<HealthParticle> _particles = [];
  final int _particleCount = 20;

  @override
  void initState() {
    super.initState();

    // Pulse animation for brain
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);

    // Wave animation for energy rings
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );
    _waveController.repeat();

    // Particle animation
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 50),
    )..addListener(() {
        _updateParticles();
      });
    _particleController.repeat();

    // Rotation animation for critical state
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );

    _initializeParticles();
  }

  void _initializeParticles() {
    _particles = List.generate(_particleCount, (index) {
      final angle = (index / _particleCount) * 2 * math.pi;
      final distance = 110.0 + (index % 3) * 15.0;
      return HealthParticle(
        position: Offset(
          math.cos(angle) * distance,
          math.sin(angle) * distance,
        ),
        size: 2.5 + math.Random().nextDouble() * 2.5,
        speed: 0.4 + (index % 5) * 0.1,
        angle: angle,
        color: _brainColor.withOpacity(0.7),
      );
    });
  }

  void _updateParticles() {
    setState(() {
      final time = DateTime.now().millisecondsSinceEpoch / 1000.0;

      for (int i = 0; i < _particles.length; i++) {
        var particle = _particles[i];

        // Slower, smoother rotation
        particle.angle += particle.speed * 0.01;

        // Instead of a wavy path dependent on angle, we assign
        // independent orbit layers based on the index
        final layerIndex = i % 4; // 4 distinct layers
        final baseDistance = 110.0 + (layerIndex * 12.0);

        // "Breathing" effect: Particles float in and out gently over time
        // The (i * 0.5) ensures they don't all breathe in sync
        final breathingOffset = math.sin(time * 2 + (i * 0.5)) * 4.0;

        final distance = baseDistance + breathingOffset;

        particle.position = Offset(
          math.cos(particle.angle) * distance,
          math.sin(particle.angle) * distance,
        );

        // Flicker opacity slightly for energy effect
        final flicker = 0.6 + math.sin(time * 5 + i) * 0.2;
        particle.color = _brainColor.withOpacity(flicker.clamp(0.2, 0.8));
      }
    });
  }

  @override
  void didUpdateWidget(BrainAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.usageMinutes != widget.usageMinutes ||
        oldWidget.limitMinutes != widget.limitMinutes) {
      _updateAnimationSpeed();
    }
  }

  void _updateAnimationSpeed() {
    if (_healthState == BrainHealthState.critical) {
      _rotationController.repeat();
      _pulseController.duration = const Duration(milliseconds: 1000);
    } else {
      _rotationController.stop();
      _pulseController.duration = const Duration(milliseconds: 2000);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    _particleController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  BrainHealthState get _healthState {
    if (widget.limitMinutes == 0) return BrainHealthState.healthy;
    final percentage = widget.usageMinutes / widget.limitMinutes;
    if (percentage <= 0.5) return BrainHealthState.healthy;
    if (percentage <= 0.75) return BrainHealthState.moderate;
    if (percentage <= 1.0) return BrainHealthState.warning;
    return BrainHealthState.critical;
  }

  Color get _brainColor {
    switch (_healthState) {
      case BrainHealthState.healthy:
        return AppColors.healthGreen;
      case BrainHealthState.moderate:
        return AppColors.healthYellow;
      case BrainHealthState.warning:
        return AppColors.healthOrange;
      case BrainHealthState.critical:
        return AppColors.healthRed;
    }
  }

  double get _brainOpacity {
    switch (_healthState) {
      case BrainHealthState.healthy:
        return 1.0; // Fully visible, no dullness
      case BrainHealthState.moderate:
        return 0.95; // Very slight fade
      case BrainHealthState.warning:
        return 0.85;
      case BrainHealthState.critical:
        return 0.7; // Even critical should remain somewhat visible
    }
  }

  double get _brainBrightness {
    // These values act as a multiplier for the RGB channels.
    // > 1.0 makes it brighter/whiter.
    switch (_healthState) {
      case BrainHealthState.healthy:
        return 1.3; // Boosted from 1.2
      case BrainHealthState.moderate:
        return 1.1;
      case BrainHealthState.warning:
        return 0.9;
      case BrainHealthState.critical:
        return 0.7;
    }
  }

  List<Color> get _gradientColors {
    switch (_healthState) {
      case BrainHealthState.healthy:
        return [
          AppColors.healthGreen.withOpacity(0.3),
          AppColors.healthGreen.withOpacity(0.1),
          Colors.transparent,
        ];
      case BrainHealthState.moderate:
        return [
          AppColors.healthYellow.withOpacity(0.3),
          AppColors.healthYellow.withOpacity(0.1),
          Colors.transparent,
        ];
      case BrainHealthState.warning:
        return [
          AppColors.healthOrange.withOpacity(0.4),
          AppColors.healthOrange.withOpacity(0.2),
          Colors.transparent,
        ];
      case BrainHealthState.critical:
        return [
          AppColors.healthRed.withOpacity(0.5),
          AppColors.healthRed.withOpacity(0.3),
          Colors.transparent,
        ];
    }
  }

  String get _stateLabel {
    switch (_healthState) {
      case BrainHealthState.healthy:
        return 'Healthy';
      case BrainHealthState.moderate:
        return 'Moderate';
      case BrainHealthState.warning:
        return 'Warning';
      case BrainHealthState.critical:
        return 'Critical';
    }
  }

  IconData get _stateIcon {
    switch (_healthState) {
      case BrainHealthState.healthy:
        return Icons.check_circle;
      case BrainHealthState.moderate:
        return Icons.info;
      case BrainHealthState.warning:
        return Icons.warning_amber;
      case BrainHealthState.critical:
        return Icons.error;
    }
  }

  double get _usagePercentage {
    if (widget.limitMinutes == 0) return 0;
    return (widget.usageMinutes / widget.limitMinutes).clamp(0.0, 1.0);
  }

  String _formatTime(int minutes) {
    if (minutes < 60) {
      return '${minutes}m';
    }
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (mins == 0) {
      return '${hours}h';
    }
    return '${hours}h ${mins}m';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Usage percentage at top
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _brainColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _brainColor.withOpacity(0.3), width: 1.5),
          ),
          child: Text(
            '${(_usagePercentage * 100).toInt()}% of daily limit',
            style: AppTextStyles.labelLarge.copyWith(
              color: _brainColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Brain with enhanced effects
        SizedBox(
          width: 280,
          height: 280,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Animated energy waves (behind brain)
              ...List.generate(3, (index) => _buildEnergyWave(index)),

              // Particle system (behind brain)
              CustomPaint(
                size: const Size(280, 280),
                painter: ParticlePainter(
                  particles: _particles,
                  healthState: _healthState,
                ),
              ),

              // Main brain container (on top with higher z-index)
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _pulseAnimation.value,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            _brainColor.withOpacity(0.2), // Inner glow
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.7],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _brainColor.withOpacity(0.4),
                            blurRadius: 30,
                            spreadRadius: 5,
                          ),
                          BoxShadow(
                            color: _brainColor.withOpacity(0.2),
                            blurRadius: 30,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: AnimatedBuilder(
                        animation: _rotationController,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _healthState == BrainHealthState.critical
                                ? _rotationController.value * 0.1 * math.pi
                                : 0,
                            child: Opacity(
                              opacity: _brainOpacity,
                              child: ColorFiltered(
                                colorFilter: ColorFilter.matrix([
                                  _brainBrightness,
                                  0,
                                  0,
                                  0,
                                  0,
                                  0,
                                  _brainBrightness,
                                  0,
                                  0,
                                  0,
                                  0,
                                  0,
                                  _brainBrightness,
                                  0,
                                  0,
                                  0,
                                  0,
                                  0,
                                  1,
                                  0,
                                ]),
                                child: Lottie.asset(
                                  'assets/brain.json',
                                  width: 160,
                                  height: 160,
                                  fit: BoxFit.contain,
                                  animate: true,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Enhanced health state label with animation
        TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 500),
          tween: Tween(begin: 0.0, end: 1.0),
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _brainColor.withOpacity(0.15),
                      _brainColor.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: _brainColor, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: _brainColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _stateIcon,
                      color: _brainColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _stateLabel,
                      style: AppTextStyles.labelLarge.copyWith(
                        color: _brainColor,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        // Health message with animation
        if (widget.showMessage && widget.healthMessage != null) ...[
          const SizedBox(height: 20),
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 400),
            tween: Tween(begin: 0.0, end: 1.0),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: Opacity(
                  opacity: value,
                  child: child,
                ),
              );
            },
            child: GestureDetector(
              onTap: widget.onMessageDismiss,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _brainColor.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: _brainColor.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: _brainColor,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.healthMessage!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    if (widget.onMessageDismiss != null)
                      Icon(Icons.close,
                          size: 18,
                          color: Theme.of(context).textTheme.bodySmall?.color),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEnergyWave(int index) {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (context, child) {
        final offset = (index * 0.33);
        final animValue = (_waveController.value + offset) % 1.0;
        final scale = 0.5 + (animValue * 0.5);
        final opacity = (1.0 - animValue) * 0.5;

        return Transform.scale(
          scale: scale,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: _brainColor.withOpacity(opacity),
                width: 2,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Theme.of(context).iconTheme.color),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 10,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Custom painter for gradient circular progress
class GradientCircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;

  GradientCircularProgressPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc with gradient effect
    if (progress > 0) {
      final progressPaint = Paint()
        ..shader = SweepGradient(
          colors: [
            color,
            color.withOpacity(0.5),
            color,
          ],
          stops: const [0.0, 0.5, 1.0],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant GradientCircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}

/// Custom painter for particle system
class ParticlePainter extends CustomPainter {
  final List<HealthParticle> particles;
  final BrainHealthState healthState;

  ParticlePainter({
    required this.particles,
    required this.healthState,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    for (var particle in particles) {
      final paint = Paint()
        ..color = particle.color
        ..style = PaintingStyle.fill;

      final position = center + particle.position;
      canvas.drawCircle(position, particle.size, paint);

      // Add glow effect for critical state
      if (healthState == BrainHealthState.critical) {
        final glowPaint = Paint()
          ..color = particle.color.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
        canvas.drawCircle(position, particle.size * 1.5, glowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) {
    return true;
  }
}
