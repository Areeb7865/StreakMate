import 'package:hive/hive.dart';

part 'subject.g.dart';

@HiveType(typeId: 0)
class Subject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final int colorValue; // Storing int for Color

  @HiveField(3)
  final int totalSyllabusHours;

  @HiveField(4)
  final List<String> topics;

  Subject({
    required this.id,
    required this.name,
    required this.colorValue,
    this.totalSyllabusHours = 0,
    this.topics = const [],
  });
}
