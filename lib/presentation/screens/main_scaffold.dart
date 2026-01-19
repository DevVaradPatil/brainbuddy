import 'package:flutter/material.dart';
import '../../services/permission_service.dart';
import 'home_screen.dart';
import 'usage_screen.dart';
import 'settings_screen.dart';
import '../widgets/permissions_modal.dart';

/// Main scaffold with bottom navigation
class MainScaffold extends StatefulWidget {
  final bool showPermissionsOnStart;

  const MainScaffold({super.key, this.showPermissionsOnStart = false});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold>
    with WidgetsBindingObserver {
  int _currentIndex = 0;
  final _pageController = PageController();

  final List<Widget> _screens = const [
    HomeScreen(),
    UsageScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.showPermissionsOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkAndShowPermissions();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh data when app comes to foreground
      _refreshCurrentScreen();
    }
  }

  void _refreshCurrentScreen() {
    // This will trigger refresh in child screens
    setState(() {});
  }

  Future<void> _checkAndShowPermissions() async {
    final permissionService = PermissionService.instance;
    final hasUsagePermission =
        await permissionService.hasUsageStatsPermission();
    final hasNotificationPermission =
        await permissionService.hasNotificationPermission();

    if (!hasUsagePermission || !hasNotificationPermission) {
      if (mounted) {
        await Future.delayed(const Duration(seconds: 1));
        _showPermissionsModal();
      }
    }
  }

  void _showPermissionsModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => const PermissionsModal(),
    );
  }

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() => _currentIndex = index);
        },
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            activeIcon: Icon(Icons.analytics),
            label: 'Usage',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
