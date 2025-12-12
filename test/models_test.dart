import 'package:flutter_test/flutter_test.dart';
import 'package:streakmate/models/task.dart';
import 'package:streakmate/models/study_session.dart';

void main() {
  group('Models Serialization (Basic property checks)', () {
    test('Task model properties', () {
      final now = DateTime.now();
      final task = Task(id: '1', title: 'Test Task', createdAt: now);
      
      expect(task.id, '1');
      expect(task.title, 'Test Task');
      expect(task.isCompleted, false);
      expect(task.createdAt, now);
      
      final updated = task.copyWith(isCompleted: true);
      expect(updated.isCompleted, true);
    });

    test('StudySession model properties', () {
      final now = DateTime.now();
      final session = StudySession(id: '1', startTime: now, durationSeconds: 60);
      
      expect(session.id, '1');
      expect(session.durationSeconds, 60);
    });
  });
}
