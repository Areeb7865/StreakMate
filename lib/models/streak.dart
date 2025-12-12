import 'package:hive/hive.dart';

part 'streak.g.dart';

@HiveType(typeId: 4)
class Streak {
  @HiveField(0)
  final int currentStreak;

  @HiveField(1)
  final DateTime lastCheckIn;

  @HiveField(2)
  final int maxStreak;

  Streak({
    required this.currentStreak,
    required this.lastCheckIn,
    required this.maxStreak,
  });

  Streak copyWith({
    int? currentStreak,
    DateTime? lastCheckIn,
    int? maxStreak,
  }) {
    return Streak(
      currentStreak: currentStreak ?? this.currentStreak,
      lastCheckIn: lastCheckIn ?? this.lastCheckIn,
      maxStreak: maxStreak ?? this.maxStreak,
    );
  }
}
