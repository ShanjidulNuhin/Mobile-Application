// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/student_class_schedule.dart';
import '../services/student_hub_store.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  String _selectedDay = todayWeekdayName();

  Future<void> _showClassDialog({StudentClassSchedule? existing}) async {
    final result = await showDialog<StudentClassSchedule>(
      context: context,
      builder: (dialogContext) => _ClassFormDialog(
        existing: existing,
        initialDay: _selectedDay,
      ),
    );

    if (!mounted || result == null) return;

    if (existing == null) {
      await StudentHubStore.instance.addClass(
        course: result.course,
        day: result.day,
        startMinutes: result.startMinutes,
        endMinutes: result.endMinutes,
        room: result.room,
      );
    } else {
      await StudentHubStore.instance.updateClass(result);
    }

    if (!mounted) return;
    setState(() => _selectedDay = result.day);
  }

  Future<void> _deleteClass(StudentClassSchedule classItem) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete class?'),
        content: Text('Remove "${classItem.course}" from your timetable?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await StudentHubStore.instance.deleteClass(classItem.id);
  }

  @override
  Widget build(BuildContext context) {
    final store = StudentHubStore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('My Timetable')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'timetable_fab',
        onPressed: () => _showClassDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add class'),
      ),
      body: ValueListenableBuilder<List<StudentClassSchedule>>(
        valueListenable: store.timetable,
        builder: (context, classes, _) {
          final dayClasses = classes
              .where((classItem) => classItem.day == _selectedDay)
              .toList()
            ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              const Text(
                'Your weekly schedule',
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Add your classes and keep your schedule in one place.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: kWeekdays.map((day) {
                    final count =
                        classes.where((item) => item.day == day).length;
                    final label = count > 0
                        ? '${day.substring(0, 3)} ($count)'
                        : day.substring(0, 3);
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(label),
                        selected: _selectedDay == day,
                        onSelected: (_) => setState(() => _selectedDay = day),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              if (dayClasses.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 28,
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.event_available_outlined,
                          size: 44,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No classes on $_selectedDay',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tap “Add class” to build your timetable.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...dayClasses.map((classItem) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: Container(
                        width: 4,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      title: Text(
                        classItem.course,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '${formatMinutesOfDay(classItem.startMinutes)} – '
                          '${formatMinutesOfDay(classItem.endMinutes)}\n'
                          '${classItem.room}',
                        ),
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        tooltip: 'Class options',
                        onSelected: (choice) {
                          if (choice == 'edit') {
                            _showClassDialog(existing: classItem);
                          } else if (choice == 'delete') {
                            _deleteClass(classItem);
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
                }),
              if (classes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  '${classes.length} class${classes.length == 1 ? '' : 'es'} '
                  'saved across your week',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ClassFormDialog extends StatefulWidget {
  const _ClassFormDialog({
    this.existing,
    required this.initialDay,
  });

  final StudentClassSchedule? existing;
  final String initialDay;

  @override
  State<_ClassFormDialog> createState() => _ClassFormDialogState();
}

class _ClassFormDialogState extends State<_ClassFormDialog> {
  late final TextEditingController _courseController;
  late final TextEditingController _roomController;
  late String _selectedDay;
  late int _startMinutes;
  late int _endMinutes;

  @override
  void initState() {
    super.initState();
    _courseController =
        TextEditingController(text: widget.existing?.course ?? '');
    _roomController = TextEditingController(text: widget.existing?.room ?? '');
    _selectedDay = widget.existing?.day ?? widget.initialDay;
    _startMinutes = widget.existing?.startMinutes ?? 9 * 60;
    _endMinutes = widget.existing?.endMinutes ?? 10 * 60;
  }

  @override
  void dispose() {
    _courseController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  Future<void> _chooseTime({required bool isStart}) async {
    final currentMinutes = isStart ? _startMinutes : _endMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: currentMinutes ~/ 60,
        minute: currentMinutes % 60,
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        final minutes = picked.hour * 60 + picked.minute;
        if (isStart) {
          _startMinutes = minutes;
        } else {
          _endMinutes = minutes;
        }
      });
    }
  }

  void _submit() {
    final course = _courseController.text.trim();
    final room = _roomController.text.trim();
    if (course.isEmpty || _endMinutes <= _startMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter a course name and an end time after the start time.',
          ),
        ),
      );
      return;
    }

    Navigator.pop(
      context,
      StudentClassSchedule(
        id: widget.existing?.id ??
            StudentHubStore.instance.generateId('class'),
        course: course,
        day: _selectedDay,
        startMinutes: _startMinutes,
        endMinutes: _endMinutes,
        room: room.isEmpty ? 'Room not set' : room,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return AlertDialog(
      title: Text(isEditing ? 'Edit class' : 'Add class'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _courseController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Course name',
                hintText: 'e.g. Database Management Systems',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedDay,
              decoration: const InputDecoration(labelText: 'Day'),
              items: kWeekdays
                  .map(
                    (day) => DropdownMenuItem(
                      value: day,
                      child: Text(day),
                    ),
                  )
                  .toList(),
              onChanged: (day) {
                if (day != null) {
                  setState(() => _selectedDay = day);
                }
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _chooseTime(isStart: true),
                    icon: const Icon(Icons.login),
                    label: Text('Start\n${formatMinutesOfDay(_startMinutes)}'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _chooseTime(isStart: false),
                    icon: const Icon(Icons.logout),
                    label: Text('End\n${formatMinutesOfDay(_endMinutes)}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _roomController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Room / location',
                hintText: 'e.g. Room 301',
              ),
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
          child: Text(isEditing ? 'Save changes' : 'Add class'),
        ),
      ],
    );
  }
}
