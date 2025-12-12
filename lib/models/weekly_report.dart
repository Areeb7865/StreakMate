import 'package:hive/hive.dart';

part 'weekly_report.g.dart';

@HiveType(typeId: 5)
class WeeklyReport {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime weekStart;

  @HiveField(2)
  final String aiSummary;

  @HiveField(3)
  final List<String> suggestions;

  @HiveField(4)
  final DateTime generatedAt;

  WeeklyReport({
    required this.id,
    required this.weekStart,
    required this.aiSummary,
    this.suggestions = const [],
    required this.generatedAt,
  });
}
