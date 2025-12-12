import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/diary_theme.dart';
import '../widgets/diary_button.dart';
import 'dashboard_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DiaryTheme.pageBackground,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (p) => setState(() => _page = p),
                children: [
                  _buildPage(
                    title: "Welcome to StreakMate",
                    description: "Your personal study diary and habit tracker.",
                    icon: Icons.auto_stories,
                  ),
                  _buildPage(
                    title: "Track Your Focus",
                    description: "Monitor your study sessions and reduce screen time distractions.",
                    icon: Icons.timer,
                  ),
                  _buildPage(
                    title: "Your Privacy First",
                    description: "All your data is stored locally on your device. You are in control.",
                    icon: Icons.security,
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) => _buildDot(index == _page)),
            ),
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: DiaryButton(
                label: _page == 2 ? "Get Started" : "Next",
                onPressed: () async {
                  if (_page < 2) {
                    _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                  } else {
                    // Finish
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('seen_onboarding', true);
                    if (context.mounted) {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage({required String title, required String description, required IconData icon}) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 100, color: DiaryTheme.primaryAccent.withOpacity(0.8)),
          const SizedBox(height: 48),
          Text(
            title,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDot(bool active) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: active ? 12 : 8,
      height: active ? 12 : 8,
      decoration: BoxDecoration(
        color: active ? DiaryTheme.primaryAccent : Colors.grey[300],
        shape: BoxShape.circle,
      ),
    );
  }
}
