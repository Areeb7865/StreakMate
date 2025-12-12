import 'package:hive/hive.dart';

part 'task.g.dart';

@HiveType(typeId: 1)
class Task {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final bool isCompleted;

  @HiveField(3)
  final String? subjectId;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final int estimatedMinutes;

  @HiveField(6)
  final int order;

  @HiveField(7)
  final DateTime? scheduledDate;

  Task({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.subjectId,
    required this.createdAt,
    this.estimatedMinutes = 0,
    this.order = 0,
    this.scheduledDate,
  });

  Task copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    String? subjectId,
    DateTime? createdAt,
    int? estimatedMinutes,
    int? order,
    DateTime? scheduledDate,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      subjectId: subjectId ?? this.subjectId,
      createdAt: createdAt ?? this.createdAt,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      order: order ?? this.order,
      scheduledDate: scheduledDate ?? this.scheduledDate,
    );
  }
}
