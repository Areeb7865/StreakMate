import 'package:hive/hive.dart';

part 'habit.g.dart';

@HiveType(typeId: 3)
class Habit {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final List<DateTime> checkIns;

  Habit({
    required this.id,
    required this.name,
    this.checkIns = const [],
  });
}
