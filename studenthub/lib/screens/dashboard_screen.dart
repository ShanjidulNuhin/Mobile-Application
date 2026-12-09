// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/student_class_schedule.dart';
import '../models/student_profile.dart';
import '../models/student_task.dart';
import '../services/student_hub_store.dart';
import '../widgets/summary_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    this.onNavigateToTab,
  });

  final ValueChanged<int>? onNavigateToTab;

  void _showNotificationsSheet(
    BuildContext context, {
    required bool enabled,
    required List<StudentTask> pendingTasks,
    required List<StudentClassSchedule> todayClasses,
    required String todayName,
  }) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.notifications_active_outlined),
                    const SizedBox(width: 10),
                    const Text(
                      'Daily Overview',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Chip(
                      label: Text(enabled ? 'Enabled' : 'Muted'),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (!enabled)
                  const Text(
                    'Notifications are currently turned off in Settings.',
                  )
                else ...[
                  Text(
                    '$todayName: ${todayClasses.length} '
                    'class${todayClasses.length == 1 ? '' : 'es'} scheduled.',
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'You have ${pendingTasks.length} pending '
                    'task${pendingTasks.length == 1 ? '' : 's'}.',
                  ),
                  if (todayClasses.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Next class: ${todayClasses.first.course} '
                      '(${formatMinutesOfDay(todayClasses.first.startMinutes)})',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = StudentHubStore.instance;
    final todayName = todayWeekdayName();

    return ValueListenableBuilder<List<StudentTask>>(
      valueListenable: store.tasks,
      builder: (context, tasks, _) {
        return ValueListenableBuilder<List<StudentClassSchedule>>(
          valueListenable: store.timetable,
          builder: (context, allClasses, _) {
            return ValueListenableBuilder<StudentProfile>(
              valueListenable: store.profile,
              builder: (context, profile, _) {
                final completedCount =
                    tasks.where((task) => task.isCompleted).length;
                final pendingTasks =
                    tasks.where((task) => !task.isCompleted).toList();
                final todayClasses = allClasses
                    .where((item) => item.day == todayName)
                    .toList()
                  ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));

                final displayName = profile.name == 'Student Name'
                    ? 'Student'
                    : profile.name.split(' ').first;
                final previewTasks = (pendingTasks.isNotEmpty
                        ? pendingTasks
                        : tasks)
                    .take(3)
                    .toList();

                return Scaffold(
                  appBar: AppBar(
                    title: const Text(
                      'StudentHub',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    actions: [
                      ValueListenableBuilder<bool>(
                        valueListenable: store.notificationsEnabled,
                        builder: (context, enabled, _) {
                          return IconButton(
                            onPressed: () => _showNotificationsSheet(
                              context,
                              enabled: enabled,
                              pendingTasks: pendingTasks,
                              todayClasses: todayClasses,
                              todayName: todayName,
                            ),
                            icon: Icon(
                              enabled
                                  ? Icons.notifications_outlined
                                  : Icons.notifications_off_outlined,
                            ),
                            tooltip: 'Daily Overview',
                          );
                        },
                      ),
                    ],
                  ),
                  body: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        'Hello, $displayName! 👋',
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Ready to make today productive?',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: SummaryCard(
                              title: 'Total Tasks',
                              value: '${tasks.length}',
                              icon: Icons.assignment_outlined,
                              color: const Color(0xFF4F46E5),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SummaryCard(
                              title: 'Remaining',
                              value: '${pendingTasks.length}',
                              icon: Icons.pending_actions_outlined,
                              color: const Color(0xFF059669),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.check_circle_outline,
                            color: Color(0xFF059669),
                          ),
                          title: Text('$completedCount tasks completed'),
                          subtitle: const Text('Every step forward counts.'),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Today's Classes ($todayName)",
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (onNavigateToTab != null)
                            TextButton(
                              onPressed: () => onNavigateToTab!(2),
                              child: const Text('Timetable'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (todayClasses.isEmpty)
                        Card(
                          child: ListTile(
                            leading: Icon(
                              Icons.event_available_outlined,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            title: Text('No classes scheduled for $todayName'),
                            subtitle: const Text(
                              'Tap Timetable to add your weekly schedule.',
                            ),
                            onTap: onNavigateToTab != null
                                ? () => onNavigateToTab!(2)
                                : null,
                          ),
                        )
                      else
                        ...todayClasses.take(3).map((classItem) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: Icon(
                                Icons.schedule,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              title: Text(
                                classItem.course,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${formatMinutesOfDay(classItem.startMinutes)} – '
                                '${formatMinutesOfDay(classItem.endMinutes)} • '
                                '${classItem.room}',
                              ),
                            ),
                          );
                        }),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            pendingTasks.isNotEmpty
                                ? 'Upcoming Tasks'
                                : "Today's Tasks",
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (onNavigateToTab != null)
                            TextButton(
                              onPressed: () => onNavigateToTab!(1),
                              child: const Text('View all'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (tasks.isEmpty)
                        Card(
                          child: ListTile(
                            leading: Icon(
                              Icons.add_task_outlined,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            title: const Text('No tasks yet'),
                            subtitle: const Text(
                              'Visit the Tasks tab to add your first task.',
                            ),
                            onTap: onNavigateToTab != null
                                ? () => onNavigateToTab!(1)
                                : null,
                          ),
                        )
                      else
                        ...previewTasks.map((task) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: CheckboxListTile(
                              value: task.isCompleted,
                              onChanged: (value) =>
                                  store.toggleTask(task.id, value ?? false),
                              controlAffinity: ListTileControlAffinity.leading,
                              title: Text(
                                task.title,
                                style: TextStyle(
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                              subtitle: Text(task.subject),
                              secondary: Text(
                                task.isCompleted ? 'Done' : 'Pending',
                                style: TextStyle(
                                  color: task.isCompleted
                                      ? Colors.green
                                      : Colors.orange.shade800,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
