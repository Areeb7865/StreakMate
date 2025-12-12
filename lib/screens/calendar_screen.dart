import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../theme/diary_theme.dart';
import '../data/db_service.dart';
import '../models/task.dart';
import '../widgets/notebook_task_card.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(dbServiceProvider);
    final tasks = db.getAllTasks();

    // Map tasks to dates
    final events = <DateTime, List<Task>>{};
    for (var task in tasks) {
      final date = task.scheduledDate ?? task.createdAt;
      final day = DateTime(date.year, date.month, date.day);
      if (events[day] == null) events[day] = [];
      events[day]!.add(task);
    }

    final selectedTasks = _selectedDay == null 
        ? <Task>[] 
        : events[DateTime(_selectedDay!.year, _selectedDay!.month, _selectedDay!.day)] ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: Column(
        children: [
          TableCalendar<Task>(
            firstDay: DateTime.utc(2020, 10, 16),
            lastDay: DateTime.utc(2030, 3, 14),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            eventLoader: (day) {
               return events[DateTime(day.year, day.month, day.day)] ?? [];
            },
            calendarStyle: const CalendarStyle(
              markerDecoration: BoxDecoration(
                color: DiaryTheme.secondaryAccent,
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: DiaryTheme.primaryAccent,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: Color(0xFFE3F2FD),
                shape: BoxShape.circle,
              ),
              todayTextStyle: TextStyle(color: Colors.black),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              color: DiaryTheme.cardBackground,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: selectedTasks.length,
                itemBuilder: (context, index) {
                  return NotebookTaskCard(
                    task: selectedTasks[index],
                    onTap: () {},
                    isCompleted: selectedTasks[index].isCompleted,
                    onComplete: () async {
                       // Complete logic
                       final task = selectedTasks[index];
                       await ref.read(dbServiceProvider).updateTask(task.copyWith(isCompleted: !task.isCompleted));
                       setState(() {});
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: DiaryTheme.primaryAccent,
        child: const Icon(Icons.add),
        onPressed: () {
          // Add Task on selected date
          _showAddTaskDialog(context, ref, _selectedDay ?? DateTime.now());
        },
      ),
    );
  }
  
  void _showAddTaskDialog(BuildContext context, WidgetRef ref, DateTime date) {
     final controller = TextEditingController();
     showDialog(
       context: context,
       builder: (context) => AlertDialog(
         title: Text("Add Event/Task for ${date.day}/${date.month}"),
         content: TextField(
           controller: controller,
           decoration: const InputDecoration(hintText: "Review Java Notes"),
         ),
         actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () async {
                 if (controller.text.isNotEmpty) {
                    final task = Task(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: controller.text,
                      createdAt: DateTime.now(),
                      scheduledDate: date,
                    );
                    await ref.read(dbServiceProvider).addTask(task);
                    if (context.mounted) Navigator.pop(context);
                    setState(() {});
                 }
              },
              child: const Text("Save"),
            )
         ],
       ),
     );
  }
}
