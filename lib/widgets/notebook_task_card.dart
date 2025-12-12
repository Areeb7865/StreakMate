import 'package:flutter/material.dart';
import '../theme/diary_theme.dart';
import '../models/task.dart';
import 'dart:math' as math;

class NotebookTaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback? onComplete;
  final bool isCompleted;

  const NotebookTaskCard({
    super.key,
    required this.task,
    required this.onTap,
    this.onComplete,
    this.isCompleted = false,
  });

  @override
  Widget build(BuildContext context) {
    // Random subtle rotation for "stacked" feel, deterministic based on ID hash
    final double rotation = (task.id.hashCode % 3 - 1) * 0.015; 

    return Transform.rotate(
      angle: rotation,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: DiaryTheme.cardBackground,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              offset: const Offset(2, 4),
              blurRadius: 6,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CustomPaint(
            painter: RuledLinePainter(),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    // Checkbox / Status
                    InkWell(
                      onTap: onComplete,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isCompleted ? DiaryTheme.secondaryAccent : DiaryTheme.textMuted,
                            width: 2,
                          ),
                          color: isCompleted ? DiaryTheme.secondaryAccent : Colors.transparent,
                        ),
                        child: isCompleted
                            ? const Icon(Icons.check, size: 16, color: Colors.white)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Task Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                                  color: isCompleted ? DiaryTheme.textMuted : DiaryTheme.handwrittenText,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          if (task.estimatedMinutes > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '${task.estimatedMinutes} min',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Subject Indicator
                    if (task.subjectId != null)
                      Container(
                         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                         decoration: BoxDecoration(
                           color: DiaryTheme.primaryAccent.withOpacity(0.1),
                           borderRadius: BorderRadius.circular(8),
                         ),
                         child: Text(
                           'Subject', // Todo: Resolve Subject Name
                           style: TextStyle(
                             fontSize: 10,
                             color: DiaryTheme.primaryAccent,
                             fontWeight: FontWeight.bold,
                           ),
                         ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RuledLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.withOpacity(0.1) // Light blue ruled lines
      ..strokeWidth = 1;

    const double lineHeight = 28.0;
    double dy = lineHeight;

    while (dy < size.height) {
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), paint);
      dy += lineHeight;
    }
    
    // Optional: Vertical red margin line
    final marginPaint = Paint()
      ..color = Colors.red.withOpacity(0.1)
      ..strokeWidth = 1;
    canvas.drawLine(const Offset(40, 0), Offset(40, size.height), marginPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
