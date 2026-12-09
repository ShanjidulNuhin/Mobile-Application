// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/student_task.dart';
import '../services/student_hub_store.dart';

enum _TaskFilter { all, pending, completed }

String _formatTaskDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  _TaskFilter _filter = _TaskFilter.all;

  Future<void> _showTaskDialog({StudentTask? existing}) async {
    final result = await showDialog<StudentTask>(
      context: context,
      builder: (dialogContext) => _TaskFormDialog(existing: existing),
    );

    if (!mounted || result == null) return;

    if (existing == null) {
      await StudentHubStore.instance.addTask(
        title: result.title,
        subject: result.subject,
        dueDate: result.dueDate,
      );
    } else {
      await StudentHubStore.instance.updateTask(result);
    }
  }

  Future<void> _deleteTask(StudentTask task, int index) async {
    final store = StudentHubStore.instance;
    await store.deleteTask(task.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${task.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreTask(task, index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final store = StudentHubStore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'tasks_fab',
        onPressed: () => _showTaskDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
      body: ValueListenableBuilder<List<StudentTask>>(
        valueListenable: store.tasks,
        builder: (context, tasks, _) {
          final completedCount =
              tasks.where((task) => task.isCompleted).length;
          final progress =
              tasks.isEmpty ? 0.0 : completedCount / tasks.length;

          final filteredTasks = switch (_filter) {
            _TaskFilter.all => tasks,
            _TaskFilter.pending =>
              tasks.where((task) => !task.isCompleted).toList(),
            _TaskFilter.completed =>
              tasks.where((task) => task.isCompleted).toList(),
          };

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.check_circle_outline, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$completedCount of ${tasks.length} completed',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text('Keep making progress!'),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: Text('All (${tasks.length})'),
                          selected: _filter == _TaskFilter.all,
                          onSelected: (_) =>
                              setState(() => _filter = _TaskFilter.all),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(
                            'Pending (${tasks.length - completedCount})',
                          ),
                          selected: _filter == _TaskFilter.pending,
                          onSelected: (_) =>
                              setState(() => _filter = _TaskFilter.pending),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text('Done ($completedCount)'),
                          selected: _filter == _TaskFilter.completed,
                          onSelected: (_) =>
                              setState(() => _filter = _TaskFilter.completed),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: filteredTasks.isEmpty
                    ? Center(
                        child: Text(
                          tasks.isEmpty
                              ? 'No tasks yet. Tap + to add one!'
                              : 'No tasks match this filter.',
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 88),
                        itemCount: filteredTasks.length,
                        itemBuilder: (context, index) {
                          final task = filteredTasks[index];
                          final originalIndex = tasks.indexOf(task);
                          final subtitleParts = [
                            task.subject,
                            if (task.dueDate != null)
                              'Due ${_formatTaskDate(task.dueDate!)}',
                          ];

                          return Card(
                            child: CheckboxListTile(
                              value: task.isCompleted,
                              onChanged: (value) =>
                                  store.toggleTask(task.id, value ?? false),
                              title: Text(
                                task.title,
                                style: TextStyle(
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                              subtitle: Text(subtitleParts.join(' • ')),
                              controlAffinity: ListTileControlAffinity.leading,
                              secondary: PopupMenuButton<String>(
                                tooltip: 'Task options',
                                onSelected: (choice) {
                                  if (choice == 'edit') {
                                    _showTaskDialog(existing: task);
                                  } else if (choice == 'delete') {
                                    _deleteTask(task, originalIndex);
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: ListTile(
                                      leading: Icon(Icons.edit_outlined),
                                      title: Text('Edit'),
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: ListTile(
                                      leading: Icon(Icons.delete_outline),
                                      title: Text('Delete'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TaskFormDialog extends StatefulWidget {
  const _TaskFormDialog({this.existing});

  final StudentTask? existing;

  @override
  State<_TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<_TaskFormDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _subjectController;
  DateTime? _selectedDueDate;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.existing?.title ?? '');
    _subjectController =
        TextEditingController(text: widget.existing?.subject ?? '');
    _selectedDueDate = widget.existing?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDueDate = picked);
    }
  }

  void _submit() {
    final title = _titleController.text.trim();
    final subject = _subjectController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a task name.'),
        ),
      );
      return;
    }

    final existing = widget.existing;
    if (existing == null) {
      Navigator.pop(
        context,
        StudentTask(
          id: StudentHubStore.instance.generateId('task'),
          title: title,
          subject: subject.isEmpty ? 'General' : subject,
          dueDate: _selectedDueDate,
        ),
      );
    } else {
      Navigator.pop(
        context,
        existing.copyWith(
          title: title,
          subject: subject.isEmpty ? 'General' : subject,
          dueDate: _selectedDueDate,
          clearDueDate: _selectedDueDate == null,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return AlertDialog(
      title: Text(isEditing ? 'Edit Task' : 'Add New Task'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Task name',
                hintText: 'e.g. Finish assignment',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _subjectController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Subject or category',
                hintText: 'e.g. Programming',
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDueDate,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(
                      _selectedDueDate == null
                          ? 'Set due date (optional)'
                          : 'Due: ${_formatTaskDate(_selectedDueDate!)}',
                    ),
                  ),
                ),
                if (_selectedDueDate != null)
                  IconButton(
                    tooltip: 'Clear due date',
                    onPressed: () {
                      setState(() => _selectedDueDate = null);
                    },
                    icon: const Icon(Icons.clear),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
