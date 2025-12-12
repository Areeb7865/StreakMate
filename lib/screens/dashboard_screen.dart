import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../data/db_service.dart';
import '../models/task.dart';
import '../models/streak.dart';
import '../theme/diary_theme.dart';
import '../widgets/notebook_task_card.dart';
import '../widgets/streak_meter.dart';
import '../widgets/diary_button.dart';
import '../features/timer/timer_widget.dart'; // Keeping existing timer widget for now
import '../features/tasks/tasks_screen.dart'; // For full list if needed
import 'calendar_screen.dart';
import 'subject_progress_screen.dart';
import 'weekly_report_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  // We'll load data in didChangeDependencies or use FutureBuilder/Stream?
  // Since DbService is sync for gets (after init), we can just build.
  // But for updates, we might need a Stream or just setState.
  // Ideally DbService exposes ValueListenable for Boxes.

  @override
  Widget build(BuildContext context) {
    final dbService = ref.watch(dbServiceProvider);
    
    // Quick Fetch (Optimize with FutureProvider later if needed)
    final tasks = dbService.getAllTasks().where((t) => !t.isCompleted).toList();
    // Sort tasks?
    
    final streak = dbService.getStreak();
    final streakDays = streak?.currentStreak ?? 0;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Handwritten Date Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('EEEE').format(DateTime.now()),
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                        Text(
                          DateFormat('MMMM d, yyyy').format(DateTime.now()),
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: DiaryTheme.textMuted,
                                fontFamily: 'Patrick Hand', 
                              ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _buildIconButton(Icons.calendar_today_outlined, () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const CalendarScreen()));
                        }),
                         const SizedBox(width: 8),
                        _buildIconButton(Icons.bar_chart_rounded, () {
                           Navigator.push(context, MaterialPageRoute(builder: (_) => const SubjectProgressScreen()));
                        }),
                         const SizedBox(width: 8),
                         _buildIconButton(Icons.summarize_outlined, () {
                           Navigator.push(context, MaterialPageRoute(builder: (_) => const WeeklyReportScreen()));
                         })
                      ],
                    )
                  ],
                ),
              ),
            ),
            
            // Streak & Summary Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    StreakMeter(streakDays: streakDays, size: 100),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                           color: Colors.white.withOpacity(0.6),
                           borderRadius: BorderRadius.circular(12),
                           border: Border.all(color: Colors.black12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Today's Focus", style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 18)),
                            const SizedBox(height: 8),
                            Text(_getTodayStudyTime(dbService), style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                            Text("${tasks.length} tasks remain", style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // Start Timer CTA
            SliverToBoxAdapter(
               child: Center(
                 child: DiaryButton(
                   label: 'Start Focus Session',
                   icon: Icons.play_arrow_rounded,
                   onPressed: () {
                     // Open Timer Modal or Page
                     _showTimerModal(context);
                   },
                 ),
               ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // Tasks Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("To-Do", style: Theme.of(context).textTheme.displayMedium),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: DiaryTheme.primaryAccent, size: 32),
                      onPressed: () {
                        // Add Task Dialog
                        _showAddTaskDialog(context, ref);
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Task Stack
            if (tasks.isEmpty)
               SliverToBoxAdapter(
                 child: Padding(
                   padding: const EdgeInsets.all(32.0),
                   child: Center(
                     child: Text(
                       "No tasks for today!\nEnjoy your free time.",
                       textAlign: TextAlign.center,
                       style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                         fontStyle: FontStyle.italic,
                         color: DiaryTheme.textMuted,
                       ),
                     ),
                   ),
                 ),
               )
            else
              SliverReorderableList(
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return ReorderableDragStartListener(
                    key: Key(task.id),
                    index: index,
                    child: Dismissible(
                      key: Key(task.id),
                      background: Container(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        color: Colors.green,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: const Icon(Icons.check, color: Colors.white),
                      ),
                      secondaryBackground: Container(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      confirmDismiss: (direction) async {
                        if (direction == DismissDirection.endToStart) { // Delete direction
                          return await showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text("Delete Task"),
                                content: const Text("Are you sure you want to delete this task?"),
                                actions: [
                                  TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text("Cancel")),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(true),
                                    child: const Text("Delete", style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              );
                            },
                          );
                        }
                        return true; // Always allow complete direction (startToEnd)
                      },
                      onDismissed: (direction) {
                        if (direction == DismissDirection.startToEnd) {
                          _completeTask(ref, task);
                        } else {
                          _deleteTask(ref, task.id);
                        }
                      },
                      child: NotebookTaskCard(
                        task: task,
                        onTap: () {
                           // Edit Task
                        },
                        onComplete: () => _completeTask(ref, task),
                        isCompleted: task.isCompleted,
                      ),
                    ),
                  );
                },
                itemCount: tasks.length,
                onReorder: (oldIndex, newIndex) {
                   _reorderTasks(ref, tasks, oldIndex, newIndex);
                },
              ),
              
            const SliverToBoxAdapter(child: SizedBox(height: 80)), // Bottom padding
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Icon(icon, color: DiaryTheme.textMain, size: 24),
      ),
    );
  }

  void _showTimerModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: DiaryTheme.pageBackground,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            const Text("Focus Timer", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const TimerWidget(), // Existing widget
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
  
  void _reorderTasks(WidgetRef ref, List<Task> currentList, int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final item = currentList.removeAt(oldIndex);
    currentList.insert(newIndex, item);

    // Update 'order' field for all affected tasks
    // For simplicity, update all. Optimize later.
    final db = ref.read(dbServiceProvider);
    for (int i = 0; i < currentList.length; i++) {
      final t = currentList[i].copyWith(order: i);
      await db.updateTask(t);
    }
    setState(() {});
  }
  
  void _completeTask(WidgetRef ref, Task task) async {
    final db = ref.read(dbServiceProvider);
    final updated = task.copyWith(isCompleted: true);
    await db.updateTask(updated);
    setState(() {}); // Refresh UI
    
    // Update streak logic here? 
    // Or check if this was the first task/habit of the day.
  }
  
  void _deleteTask(WidgetRef ref, String id) async {
    final db = ref.read(dbServiceProvider);
    await db.deleteTask(id);
    setState(() {});
  }

  void _showAddTaskDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: DiaryTheme.cardBackground,
        title: Text("New Task", style: Theme.of(context).textTheme.headlineMedium),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(
            hintText: "What do you need to do?",
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isNotEmpty) {
                final newTask = Task(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text,
                  createdAt: DateTime.now(),
                  // Defaults
                );
                await ref.read(dbServiceProvider).addTask(newTask);
                if (context.mounted) Navigator.pop(context);
                setState(() {});
              }
            },
            child: const Text("Add"),
          )
        ],
      ),
    );
  }

  String _getTodayStudyTime(DbService dbService) {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    
    final sessions = dbService.getAllSessions();
    final todaySessions = sessions.where((s) => 
      s.startTime.isAfter(startOfDay) && s.startTime.isBefore(endOfDay)
    ).toList();
    
    if (todaySessions.isEmpty) {
      return "Study not started yet";
    }
    
    final totalSeconds = todaySessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    
    if (hours > 0) {
      return "${hours}h ${minutes}m studied";
    } else {
      return "${minutes}m studied";
    }
  }
}
