import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../services/permission_service.dart';

/// Modal for requesting app permissions
class PermissionsModal extends StatefulWidget {
  const PermissionsModal({super.key});

  @override
  State<PermissionsModal> createState() => _PermissionsModalState();
}

class _PermissionsModalState extends State<PermissionsModal>
    with WidgetsBindingObserver {
  int _currentStep = 0; // 0: Usage Stats, 1: Notifications
  bool _isChecking = false;
  Timer? _permissionCheckTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startPermissionPolling();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _permissionCheckTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkCurrentPermission();
    }
  }

  void _startPermissionPolling() {
    _permissionCheckTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _checkCurrentPermission(),
    );
  }

  Future<void> _checkCurrentPermission() async {
    if (_isChecking) return;
    _isChecking = true;

    try {
      final permissionService = PermissionService.instance;

      if (_currentStep == 0) {
        final hasUsagePermission =
            await permissionService.hasUsageStatsPermission();
        if (hasUsagePermission && mounted) {
          setState(() => _currentStep = 1);
        }
      } else if (_currentStep == 1) {
        final hasNotificationPermission =
            await permissionService.hasNotificationPermission();
        if (hasNotificationPermission && mounted) {
          _completeSetup();
        }
      }
    } finally {
      _isChecking = false;
    }
  }

  Future<void> _requestCurrentPermission() async {
    final permissionService = PermissionService.instance;

    if (_currentStep == 0) {
      await permissionService.requestUsageStatsPermission();
    } else if (_currentStep == 1) {
      final granted = await permissionService.requestNotificationPermission();
      if (granted && mounted) {
        _completeSetup();
      }
    }
  }

  void _completeSetup() {
    _permissionCheckTimer?.cancel();
    Navigator.of(context).pop();
  }

  void _skipStep() {
    if (_currentStep == 0) {
      setState(() => _currentStep = 1);
    } else {
      _completeSetup();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.gray300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            // Progress indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStepIndicator(0),
                Container(
                  width: 40,
                  height: 2,
                  color: _currentStep >= 1
                      ? AppColors.primaryIndigo
                      : AppColors.gray300,
                ),
                _buildStepIndicator(1),
              ],
            ),
            const SizedBox(height: 32),
            // Icon
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryIndigo.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _currentStep == 0
                    ? Icons.bar_chart
                    : Icons.notifications_active,
                size: 48,
                color: AppColors.primaryIndigo,
              ),
            ),
            const SizedBox(height: 24),
            // Title
            Text(
              _currentStep == 0
                  ? 'Usage Access Permission'
                  : 'Enable Notifications',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            // Description
            Text(
              _currentStep == 0
                  ? 'BrainBuddy needs access to app usage data to track your screen time and help you build healthier digital habits.'
                  : 'Stay on track with mindful reminders and streak updates. We\'ll only send helpful notifications.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            // Grant button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _requestCurrentPermission,
                child: Text(
                  _currentStep == 0 ? 'Open Settings' : 'Enable Notifications',
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Skip button
            TextButton(
              onPressed: _skipStep,
              child: Text(
                'Skip for now',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.gray500,
                    ),
              ),
            ),
            if (_currentStep == 0) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warningYellow.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.warningOrange,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Find BrainBuddy in the list and enable access',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.warningOrange,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int step) {
    final isCompleted = _currentStep > step;
    final isCurrent = _currentStep == step;

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isCompleted || isCurrent
            ? AppColors.primaryIndigo
            : Theme.of(context).disabledColor,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: isCompleted
            ? const Icon(Icons.check, color: Colors.white, size: 18)
            : Text(
                '${step + 1}',
                style: TextStyle(
                  color: isCurrent ? Colors.white : AppColors.gray500,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}
