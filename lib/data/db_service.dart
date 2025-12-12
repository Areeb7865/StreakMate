import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../services/native_bridge.dart';
import '../models/task.dart';
import '../models/subject.dart';
import '../models/study_session.dart';
import '../models/habit.dart';
import '../models/streak.dart';
import '../models/weekly_report.dart';

final dbServiceProvider = Provider<DbService>((ref) => DbService());

class DbService {
  late Box<Task> _taskBox;
  late Box<StudySession> _sessionBox;
  late Box<Subject> _subjectBox;
  late Box<Habit> _habitBox;
  late Box<Streak> _streakBox;
  late Box<WeeklyReport> _weeklyReportBox;
  
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;
    
    await Hive.initFlutter();
    
    // Secure Storage & Encryption Key Logic
    const secureStorage = FlutterSecureStorage();
    String? key = await secureStorage.read(key: 'key');
    if (key == null) {
      final keyBytes = Hive.generateSecureKey();
      key = base64UrlEncode(keyBytes);
      await secureStorage.write(key: 'key', value: key);
    }
    
    final encryptionKeyUint8List = base64Url.decode(key);

    // Register Adapters
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(SubjectAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(TaskAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(StudySessionAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(HabitAdapter());
    if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(StreakAdapter());
    if (!Hive.isAdapterRegistered(5)) Hive.registerAdapter(WeeklyReportAdapter());

    // Open Boxes with encryption
    _taskBox = await Hive.openBox<Task>('tasks', encryptionCipher: HiveAesCipher(encryptionKeyUint8List));
    _sessionBox = await Hive.openBox<StudySession>('sessions', encryptionCipher: HiveAesCipher(encryptionKeyUint8List));
    _subjectBox = await Hive.openBox<Subject>('subjects', encryptionCipher: HiveAesCipher(encryptionKeyUint8List));
    _habitBox = await Hive.openBox<Habit>('habits', encryptionCipher: HiveAesCipher(encryptionKeyUint8List));
    _streakBox = await Hive.openBox<Streak>('streaks', encryptionCipher: HiveAesCipher(encryptionKeyUint8List));
    _weeklyReportBox = await Hive.openBox<WeeklyReport>('weekly_reports', encryptionCipher: HiveAesCipher(encryptionKeyUint8List));
    
    _isInitialized = true;
  }

  Future<void> _updateWidget() async {
    final native = NativeBridge(); // or inject
    // Debounce logic could be here, but for simplicity call directly.
    // Ideally use a Debouncer class.
    
    // Construct simplified JSON for widget
    final tasks = _taskBox.values.where((t) => !t.isCompleted).take(3).map((t) => {
      'id': t.id,
      'title': t.title,
    }).toList();
    
    final streak = getStreak()?.currentStreak ?? 0;
    
    final data = {
      'streak': streak,
      'tasks': tasks,
      'lastUpdated': DateTime.now().millisecondsSinceEpoch,
    };
    
    // ignore: avoid_print
    print("DB_LOG: Updating Widget JSON");
    // Fire and forget, don't await and block DB ops
    native.updateWidgetJson(data); 
  }

  // --- Tasks ---
  List<Task> getAllTasks() {
    return _taskBox.values.toList();
  }

  Future<void> addTask(Task task) async {
    await _taskBox.put(task.id, task);
    _updateWidget();
  }

  Future<void> updateTask(Task task) async {
    await _taskBox.put(task.id, task);
    _updateWidget();
  }
  
  Future<void> deleteTask(String id) async {
    await _taskBox.delete(id);
    _updateWidget();
  }

  // --- Sessions ---
  List<StudySession> getAllSessions() {
    return _sessionBox.values.toList();
  }

  Future<void> addSession(StudySession session) async {
    await _sessionBox.put(session.id, session);
    // ignore: avoid_print
    print('DB_LOG: Saved StudySession ${session.id} duration: ${session.durationSeconds}s');
  }

  // --- Subjects ---
  List<Subject> getAllSubjects() {
    return _subjectBox.values.toList();
  }

  Future<void> saveSubject(Subject subject) async {
    await _subjectBox.put(subject.id, subject);
  }

  Future<void> deleteSubject(String id) async {
    await _subjectBox.delete(id);
  }

  // --- Streaks ---
  Streak? getStreak() {
    // Assuming single streak object for global streak, or we could have multiple.
    // Prompt says: "Show circular Streak meter (top-right) with days-in-a-row"
    // and also "Implement logic to compute current streak from Habit".
    // For now, let's allow getting/setting a main streak.
    if (_streakBox.isEmpty) return null;
    return _streakBox.getAt(0); // Return first or specific key
  }

  Future<void> updateStreak(Streak streak) async {
    await _streakBox.put('main_streak', streak);
  }

  // --- Habits ---
  List<Habit> getAllHabits() => _habitBox.values.toList();
  
  Future<void> saveHabit(Habit habit) async {
    await _habitBox.put(habit.id, habit);
  }

  // --- Weekly Reports ---
  WeeklyReport? getLastWeeklyReport() {
    if (_weeklyReportBox.isEmpty) return null;
    // Assuming we want the latest
    final reports = _weeklyReportBox.values.toList()
      ..sort((a, b) => b.weekStart.compareTo(a.weekStart));
    return reports.firstOrNull;
  }

  Future<void> saveWeeklyReport(WeeklyReport report) async {
    await _weeklyReportBox.put(report.id, report);
  }
}
