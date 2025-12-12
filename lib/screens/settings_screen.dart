import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/diary_theme.dart';
import '../data/db_service.dart';
import 'subject_progress_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _aiReportEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _aiReportEnabled = prefs.getBool('enable_ai_report') ?? false;
    });
  }

  Future<void> _toggleAiReport(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('enable_ai_report', value);
    setState(() {
      _aiReportEnabled = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text("Enable Weekly AI Report"),
            subtitle: const Text("Get AI summaries of your study habits"),
            value: _aiReportEnabled,
            onChanged: _toggleAiReport,
            activeColor: DiaryTheme.primaryAccent,
          ),
          const Divider(),
          ListTile(
            title: const Text("Manage Subjects"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SubjectProgressScreen()));
            },
          ),
          const Divider(),
           ListTile(
            title: const Text("Delete All Data"),
            subtitle: const Text("This cannot be undone"),
            textColor: Colors.red,
            onTap: () {
              _showDeleteConfirm(context);
            },
          ),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              "Version 1.0.0",
              textAlign: TextAlign.center,
              style: TextStyle(color: DiaryTheme.textMuted),
            ),
          )
        ],
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete All Data?"),
        content: const Text("Are you sure? All your tasks, streaks, and sessions will be lost forever."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              // Clear Data
              // Not implemented in DbService yet, need to add clearAll or manually delete items.
              // For now, minimal stub or manually clear boxes.
              // ref.read(dbServiceProvider).clearAll(); 
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Data cleared (Stub)")));
            },
            child: const Text("Delete"),
          )
        ],
      ),
    );
  }
}
