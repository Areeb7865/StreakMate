import 'package:flutter/material.dart';
import '../theme/diary_theme.dart';

class StreakMeter extends StatelessWidget {
  final int streakDays;
  final double size;

  const StreakMeter({
    super.key,
    required this.streakDays,
    this.size = 80.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: DiaryTheme.cardBackground,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Ring
          SizedBox(
            width: size * 0.8,
            height: size * 0.8,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: 6,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.grey.withOpacity(0.2)),
            ),
          ),
          // Progress Ring (Arbitrary max of 30 days for visual fullness)
          SizedBox(
            width: size * 0.8,
            height: size * 0.8,
            child: CircularProgressIndicator(
              value: (streakDays % 30) / 30.0, // Cycle every 30 days
              strokeWidth: 6,
              strokeCap: StrokeCap.round,
              valueColor: const AlwaysStoppedAnimation<Color>(DiaryTheme.secondaryAccent),
            ),
          ),
          // Text
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$streakDays',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontSize: size * 0.35,
                  height: 1,
                  color: DiaryTheme.secondaryAccent,
                ),
              ),
              Text(
                'days',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: size * 0.15,
                  height: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
