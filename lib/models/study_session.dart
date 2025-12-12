import 'package:hive/hive.dart';

part 'study_session.g.dart';

@HiveType(typeId: 2)
class StudySession {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime startTime;

  @HiveField(2)
  final int durationSeconds;

  @HiveField(3)
  final String? subjectId;

  StudySession({
    required this.id,
    required this.startTime,
    required this.durationSeconds,
    this.subjectId,
  });
}
