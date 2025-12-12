import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:streakmate/models/study_session.dart';
import 'package:streakmate/models/task.dart';
import 'package:streakmate/models/subject.dart';
import 'package:streakmate/models/habit.dart';
import 'package:hive/hive.dart';

void main() {
  test('Integration: Hive saves and retrieves StudySession', () async {
    final tempDir = Directory.systemTemp.createTempSync();
    Hive.init(tempDir.path);
    
    // Register Adapters Manually for test
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(SubjectAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(TaskAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(StudySessionAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(HabitAdapter());

    final box = await Hive.openBox<StudySession>('test_sessions');
    
    final session = StudySession(
      id: 'session_1',
      startTime: DateTime.now(),
      durationSeconds: 120,
    );
    
    await box.put(session.id, session);
    
    final retrieved = box.get('session_1');
    
    expect(retrieved, isNotNull);
    expect(retrieved!.durationSeconds, 120);
    
    // ignore: avoid_print
    print('TEST_LOG: Successfully saved and retrieved session with duration ${retrieved.durationSeconds}');
    
    await box.close();
    tempDir.deleteSync(recursive: true);
  });
}
