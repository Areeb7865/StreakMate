import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../theme/diary_theme.dart';
import '../data/db_service.dart';
import '../models/weekly_report.dart';
import '../services/gemini_service.dart';
import '../widgets/diary_button.dart';

class WeeklyReportScreen extends ConsumerStatefulWidget {
  const WeeklyReportScreen({super.key});

  @override
  ConsumerState<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends ConsumerState<WeeklyReportScreen> {
  bool _isLoading = false;
  
  @override
  Widget build(BuildContext context) {
    final db = ref.watch(dbServiceProvider);
    final report = db.getLastWeeklyReport();
    
    // Aggregation (Mock logic or real if easy)
    final sessions = db.getAllSessions();
    // Filter for this week
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final thisWeekSessions = sessions.where((s) => s.startTime.isAfter(weekStart)).toList();
    final totalSeconds = thisWeekSessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);
    final totalHours = totalSeconds / 3600;
    
    final tasks = db.getAllTasks();
    final completedTasks = tasks.where((t) => t.isCompleted && t.createdAt.isAfter(weekStart)).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Insight')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Row
            Row(
              children: [
                Expanded(child: _buildStatCard(context, "Hours", totalHours.toStringAsFixed(1), Icons.timer)),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard(context, "Tasks", "$completedTasks", Icons.check_circle_outline)),
              ],
            ),
            const SizedBox(height: 24),
            
            // AI Report Section
            Text("AI Summary", style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: DiaryTheme.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black.withOpacity(0.05)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: _isLoading 
                  ? const Center(child: CircularProgressIndicator())
                  : report != null && _isReportFresh(report)
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(report.aiSummary, style: Theme.of(context).textTheme.bodyLarge),
                            const SizedBox(height: 20),
                            const Divider(),
                            const SizedBox(height: 10),
                            Text("Suggestions:", style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 18)),
                            const SizedBox(height: 10),
                            ...report.suggestions.map((s) => Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.lightbulb_outline, size: 18, color: DiaryTheme.secondaryAccent),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(s, style: const TextStyle(fontStyle: FontStyle.italic))),
                                ],
                              ),
                            )),
                            const SizedBox(height: 20),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                "Generated: ${DateFormat('MM/dd HH:mm').format(report.generatedAt)}",
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        )
                      : Center(
                          child: Column(
                            children: [
                              const Icon(Icons.auto_awesome, size: 48, color: DiaryTheme.secondaryAccent),
                              const SizedBox(height: 16),
                              const Text("Get AI insights on your study habits."),
                              const SizedBox(height: 16),
                              DiaryButton(
                                label: "Generate Report",
                                onPressed: () {
                                  _generateReport(ref, totalHours, completedTasks);
                                },
                              ),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
  
  bool _isReportFresh(WeeklyReport report) {
    // Consider fresh if generated within last 24h
    return DateTime.now().difference(report.generatedAt).inHours < 24;
  }

  Widget _buildStatCard(BuildContext context, String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)],
      ),
      child: Column(
        children: [
          Icon(icon, color: DiaryTheme.primaryAccent, size: 32),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
  
  Future<void> _generateReport(WidgetRef ref, double hours, int tasks) async {
    setState(() => _isLoading = true);
    
    // Prepare payload
    final service = GeminiService();
    final result = await service.generateWeeklyReport(
      userId: 'user_local',
      weekStart: DateTime.now().toIso8601String(),
      totalStudyHours: hours,
      tasksCompleted: tasks,
      screenTimeSummary: '2h Social Media', // Placeholder
    );
    
    if (result['success'] == true) {
      final summary = result['aiSummary'] ?? 'No summary available.';
      final suggestions = List<String>.from(result['suggestions'] ?? []);
      
      final report = WeeklyReport(
        id: DateTime.now().toIso8601String(),
        weekStart: DateTime.now(),
        aiSummary: summary,
        suggestions: suggestions,
        generatedAt: DateTime.now(),
      );
      
      await ref.read(dbServiceProvider).saveWeeklyReport(report);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${result['error']}")));
      }
    }
    
    if (mounted) setState(() => _isLoading = false);
  }
}
