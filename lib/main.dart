import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:workmanager/workmanager.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'data/datasources/local/storage_service.dart';
import 'services/notification_service.dart';
import 'services/background_service.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/main_scaffold.dart';

/// Background task callback for Workmanager
@pragma('vm:entry-point')
void callbackDispatcher() {
  // This is imported from background_service.dart
  Workmanager().executeTask((task, inputData) async {
    await StorageService.instance.init();
    // The actual work is done by the background_service callback
    return true;
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize timezone for notifications
  tz.initializeTimeZones();

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize services
  await StorageService.instance.init();
  await NotificationService.instance.init();
  await BackgroundService.init();
  await BackgroundService.registerPeriodicTask();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const BrainBuddyApp(),
    ),
  );
}

class BrainBuddyApp extends StatelessWidget {
  const BrainBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'BrainBuddy',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: const AppEntryPoint(),
        );
      },
    );
  }
}

/// Entry point widget that determines initial screen
class AppEntryPoint extends StatefulWidget {
  const AppEntryPoint({super.key});

  @override
  State<AppEntryPoint> createState() => _AppEntryPointState();
}

class _AppEntryPointState extends State<AppEntryPoint> {
  bool _isLoading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final userName = await StorageService.instance.getUserName();
    if (mounted) {
      setState(() {
        _isLoggedIn = userName != null && userName.isNotEmpty;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return _isLoggedIn ? const MainScaffold() : const LoginScreen();
  }
}
