import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:streakmate/data/db_service.dart';
import 'package:streakmate/theme/diary_theme.dart';
import 'screens/dashboard_screen.dart';
import 'screens/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final dbService = DbService();
  await dbService.init();
  
  final prefs = await SharedPreferences.getInstance();
  final seenOnboarding = prefs.getBool('seen_onboarding') ?? false;

  runApp(
    ProviderScope(
      overrides: [
        dbServiceProvider.overrideWithValue(dbService),
      ],
      child: StreakMateApp(seenOnboarding: seenOnboarding),
    ),
  );
}

class StreakMateApp extends StatelessWidget {
  final bool seenOnboarding;
  
  const StreakMateApp({super.key, required this.seenOnboarding});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StreakMate',
      debugShowCheckedModeBanner: false,
      theme: DiaryTheme.lightTheme,
      home: seenOnboarding ? const DashboardScreen() : const OnboardingScreen(),
    );
  }
}
