import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/db_service.dart';
import '../../models/task.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  final _titleController = TextEditingController();

  void _addTask() {
    if (_titleController.text.isEmpty) return;
    final newTask = Task(
      id: const Uuid().v4(),
      title: _titleController.text,
      createdAt: DateTime.now(),
    );
    ref.read(dbServiceProvider).addTask(newTask).then((_) {
      setState(() {});
    });
    _titleController.clear();
  }

  void _toggleTask(Task task) {
    ref.read(dbServiceProvider).updateTask(task.copyWith(isCompleted: !task.isCompleted)).then((_) {
      setState(() {});
    });
  }

  void _deleteTask(String id) {
    ref.read(dbServiceProvider).deleteTask(id).then((_) {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.read(dbServiceProvider).getAllTasks();
    // A real app would use a Stream/Provider for tasks list updates, 
    // but directly reading from box + setState is fine for this scope.

    return Scaffold(
      appBar: AppBar(title: const Text('Tasks')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'New Task'),
                  ),
                ),
                IconButton(icon: const Icon(Icons.add), onPressed: _addTask),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return ListTile(
                  leading: Checkbox(
                    value: task.isCompleted,
                    onChanged: (_) => _toggleTask(task),
                  ),
                  title: Text(task.title),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _deleteTask(task.id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
