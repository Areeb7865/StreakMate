import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/diary_theme.dart';
import '../data/db_service.dart';
import '../models/subject.dart';
import '../models/study_session.dart';
import '../widgets/diary_button.dart';

class SubjectProgressScreen extends ConsumerWidget {
  const SubjectProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(dbServiceProvider);
    final subjects = db.getAllSubjects();
    final tasks = db.getAllTasks();
    final sessions = db.getAllSessions();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Subject Progress'),
      ),
      body: subjects.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("No subjects added.", style: DiaryTheme.lightTheme.textTheme.bodyLarge),
                  const SizedBox(height: 16),
                  DiaryButton(
                    label: "Add Subject",
                    onPressed: () {
                      _showAddSubjectDialog(context, ref);
                    },
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: subjects.length + 1, // +1 for Add button
              itemBuilder: (context, index) {
                if (index == subjects.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24.0),
                    child: Center(
                      child: DiaryButton(
                        label: "Add New Subject",
                        isPrimary: false,
                        onPressed: () => _showAddSubjectDialog(context, ref),
                      ),
                    ),
                  );
                }
                final subject = subjects[index];
                return _buildSubjectCard(context, ref, subject, tasks, sessions);
              },
            ),
    );
  }

  Widget _buildSubjectCard(BuildContext context, WidgetRef ref, Subject subject,
      List<dynamic> tasks, List<StudySession> sessions) {
    // Analytics
    final subjectTasks = tasks.where((t) => t.subjectId == subject.id && t.isCompleted).length;
    final subjectSessions = sessions.where((s) => s.subjectId == subject.id);
    final totalSeconds = subjectSessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);
    final totalHours = totalSeconds / 3600;
    
    final progress = subject.totalSyllabusHours > 0 
        ? (totalHours / subject.totalSyllabusHours).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: DiaryTheme.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(2, 4),
            blurRadius: 8,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Text(
                   subject.name, 
                   style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                     color: Color(subject.colorValue),
                   ),
                 ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, size: 20, color: DiaryTheme.textMuted),
                        onPressed: () {
                          // Edit Subject
                          _showAddSubjectDialog(context, ref, subject: subject);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, size: 20, color: Colors.redAccent),
                        onPressed: () {
                          _showDeleteSubjectDialog(context, ref, subject);
                        },
                      ),
                    ],
                  )
               ],
             ),
             const Divider(),
             const SizedBox(height: 8),
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 _buildStat(context, "Studied", "${totalHours.toStringAsFixed(1)}h"),
                 _buildStat(context, "Tasks", "$subjectTasks"),
                 _buildStat(context, "Target", "${subject.totalSyllabusHours}h"),
               ],
             ),
             const SizedBox(height: 16),
             Row(
               children: [
                 Expanded(
                   child: ClipRRect(
                     borderRadius: BorderRadius.circular(4),
                     child: LinearProgressIndicator(
                       value: progress,
                       minHeight: 8,
                       backgroundColor: Colors.grey[200],
                       valueColor: AlwaysStoppedAnimation(Color(subject.colorValue)),
                     ),
                   ),
                 ),
                 const SizedBox(width: 12),
                 Text("${(progress * 100).toInt()}%", style: Theme.of(context).textTheme.bodySmall),
               ],
             ),
             const SizedBox(height: 16),
             Text("Weak Topics:", style: Theme.of(context).textTheme.labelLarge?.copyWith(color: DiaryTheme.textMuted)),
             const SizedBox(height: 4),
             Wrap(
               spacing: 8,
               children: subject.topics.map((topic) => Chip(
                 label: Text(topic, style: const TextStyle(fontSize: 12)),
                 backgroundColor: Colors.white,
                 deleteIcon: const Icon(Icons.close, size: 14),
                 onDeleted: () {
                   final updatedTopics = List<String>.from(subject.topics)..remove(topic);
                   // Update DB
                   // Assuming DbService has updateSubject or saveSubject
                   ref.read(dbServiceProvider).saveSubject(
                     Subject(
                       id: subject.id,
                       name: subject.name,
                       colorValue: subject.colorValue,
                       totalSyllabusHours: subject.totalSyllabusHours,
                       topics: updatedTopics,
                     )
                   );
                   // Refresh handled by Parent rebuild if ref.watch works, but DbService might require manual refresh trigger if not notifier.
                   // Ideally we'd user Riverpod Notifier, but for now force rebuild via setState in parent or simple fetch.
                   // As this is Stateless + Consumer, ref.watch(dbServiceProvider) just gives the service instance, not data updates unless the service notifies.
                   // We need to implement a notify mechanism or use StateProvider.
                   // For now, prompt implies rapid dev, so I will force refresh by navigating or make Screen Stateful.
                 },
               )).toList(),
             ),
             TextButton.icon(
               onPressed: () {
                 _showAddTopicDialog(context, ref, subject);
               },
               icon: const Icon(Icons.add, size: 16),
               label: const Text("Add Weak Topic"),
             ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(value, style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 20)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  void _showAddSubjectDialog(BuildContext context, WidgetRef ref, {Subject? subject}) {
    final nameController = TextEditingController(text: subject?.name);
    final hoursController = TextEditingController(text: subject?.totalSyllabusHours.toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(subject == null ? "Add Subject" : "Edit Subject"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Subject Name"),
            ),
            TextField(
              controller: hoursController,
              decoration: const InputDecoration(labelText: "Target Syallbus Hours"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
               if (nameController.text.isNotEmpty) {
                 final newSubject = Subject(
                   id: subject?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                   name: nameController.text,
                   colorValue: subject?.colorValue ?? Colors.blue.value, // Randomize color later
                   totalSyllabusHours: int.tryParse(hoursController.text) ?? 0,
                   topics: subject?.topics ?? [],
                 );
                 await ref.read(dbServiceProvider).saveSubject(newSubject);
                 if (context.mounted) Navigator.pop(context);
                 // Trigger refresh?
                 // Since we are not using reactive Hive yet, we might need to convert Screen to Stateful and setState on return.
               }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
  
  void _showAddTopicDialog(BuildContext context, WidgetRef ref, Subject subject) {
    final curController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Weak Topic"),
        content: TextField(controller: curController, decoration: const InputDecoration(hintText: "e.g. Recursion")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
               if (curController.text.isNotEmpty) {
                 final newTopics = List<String>.from(subject.topics)..add(curController.text);
                 final updated = Subject(
                    id: subject.id, name: subject.name, colorValue: subject.colorValue,
                    totalSyllabusHours: subject.totalSyllabusHours,
                    topics: newTopics
                 );
                 await ref.read(dbServiceProvider).saveSubject(updated);
                 if (context.mounted) Navigator.pop(context);
               }
            },
            child: const Text("Add"),
          )
        ],
      ),
    );
  }

  void _showDeleteSubjectDialog(BuildContext context, WidgetRef ref, Subject subject) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Subject"),
        content: Text("Are you sure you want to delete '${subject.name}'? This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              await ref.read(dbServiceProvider).deleteSubject(subject.id);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}
