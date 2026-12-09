import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/student_class_schedule.dart';
import '../models/student_profile.dart';
import '../models/student_task.dart';

class StudentHubStore {
  StudentHubStore._();

  static final StudentHubStore instance = StudentHubStore._();

  static const String _tasksKey = 'studenthub_tasks';
  static const String _timetableKey = 'studenthub_timetable';
  static const String _profileKey = 'studenthub_profile';
  static const String _darkModeKey = 'studenthub_dark_mode';
  static const String _notificationsKey = 'studenthub_notifications_enabled';

  int _idCounter = 0;

  String generateId(String prefix) {
    _idCounter += 1;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  static List<StudentTask> _defaultTasks() => [
        StudentTask(
          id: 'default_task_1',
          title: 'Complete Flutter UI',
          subject: 'Mobile Application',
        ),
        StudentTask(
          id: 'default_task_2',
          title: 'Prepare presentation slides',
          subject: 'University Project',
        ),
        StudentTask(
          id: 'default_task_3',
          title: 'Review lecture notes',
          subject: 'Computer Science',
        ),
      ];

  final ValueNotifier<List<StudentTask>> tasks =
      ValueNotifier<List<StudentTask>>(_defaultTasks());

  final ValueNotifier<List<StudentClassSchedule>> timetable =
      ValueNotifier<List<StudentClassSchedule>>([]);

  final ValueNotifier<StudentProfile> profile =
      ValueNotifier<StudentProfile>(const StudentProfile());

  final ValueNotifier<bool> isDarkMode = ValueNotifier<bool>(false);

  final ValueNotifier<bool> notificationsEnabled = ValueNotifier<bool>(true);

  Future<void> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      _loadTasks(prefs),
      _loadTimetable(prefs),
      _loadProfile(prefs),
    ]);
    isDarkMode.value = prefs.getBool(_darkModeKey) ?? false;
    notificationsEnabled.value = prefs.getBool(_notificationsKey) ?? true;
  }

  Future<void> _loadTasks(SharedPreferences prefs) async {
    final savedTasks = prefs.getStringList(_tasksKey);
    if (savedTasks == null) {
      tasks.value = _defaultTasks();
      await _saveTasks(prefs);
      return;
    }

    try {
      final loaded = <StudentTask>[];
      for (var i = 0; i < savedTasks.length; i++) {
        final decoded = jsonDecode(savedTasks[i]) as Map<String, dynamic>;
        loaded.add(StudentTask.fromJson(decoded, fallbackIndex: i));
      }
      tasks.value = loaded;
    } catch (error) {
      debugPrint('Could not load saved tasks: $error');
    }
  }

  Future<void> _loadTimetable(SharedPreferences prefs) async {
    final savedClasses = prefs.getStringList(_timetableKey);
    if (savedClasses == null) {
      timetable.value = [];
      return;
    }

    try {
      final loaded = <StudentClassSchedule>[];
      for (var i = 0; i < savedClasses.length; i++) {
        final decoded = jsonDecode(savedClasses[i]) as Map<String, dynamic>;
        loaded.add(StudentClassSchedule.fromJson(decoded, fallbackIndex: i));
      }
      timetable.value = loaded;
    } catch (error) {
      debugPrint('Could not load saved timetable: $error');
    }
  }

  Future<void> _loadProfile(SharedPreferences prefs) async {
    final rawProfile = prefs.getString(_profileKey);
    if (rawProfile == null) {
      profile.value = const StudentProfile();
      return;
    }

    try {
      final decoded = jsonDecode(rawProfile) as Map<String, dynamic>;
      profile.value = StudentProfile.fromJson(decoded);
    } catch (error) {
      debugPrint('Could not load saved profile: $error');
    }
  }

  Future<void> _saveTasks([SharedPreferences? existingPrefs]) async {
    final prefs = existingPrefs ?? await SharedPreferences.getInstance();
    final encoded = tasks.value.map((t) => jsonEncode(t.toJson())).toList();
    await prefs.setStringList(_tasksKey, encoded);
  }

  Future<void> _saveTimetable([SharedPreferences? existingPrefs]) async {
    final prefs = existingPrefs ?? await SharedPreferences.getInstance();
    final encoded =
        timetable.value.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(_timetableKey, encoded);
  }

  Future<void> addTask({
    required String title,
    required String subject,
    DateTime? dueDate,
  }) async {
    final newTask = StudentTask(
      id: generateId('task'),
      title: title,
      subject: subject.isEmpty ? 'General' : subject,
      dueDate: dueDate,
    );
    tasks.value = [...tasks.value, newTask];
    await _saveTasks();
  }

  Future<void> updateTask(StudentTask updatedTask) async {
    tasks.value = [
      for (final item in tasks.value)
        if (item.id == updatedTask.id) updatedTask else item,
    ];
    await _saveTasks();
  }

  Future<void> toggleTask(String taskId, bool isCompleted) async {
    tasks.value = [
      for (final item in tasks.value)
        if (item.id == taskId)
          item.copyWith(isCompleted: isCompleted)
        else
          item,
    ];
    await _saveTasks();
  }

  Future<void> deleteTask(String taskId) async {
    tasks.value = tasks.value.where((item) => item.id != taskId).toList();
    await _saveTasks();
  }

  Future<void> restoreTask(StudentTask task, int index) async {
    final updated = [...tasks.value];
    final safeIndex = index.clamp(0, updated.length);
    updated.insert(safeIndex, task);
    tasks.value = updated;
    await _saveTasks();
  }

  Future<void> addClass({
    required String course,
    required String day,
    required int startMinutes,
    required int endMinutes,
    required String room,
  }) async {
    final schedule = StudentClassSchedule(
      id: generateId('class'),
      course: course,
      day: day,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
      room: room.isEmpty ? 'Room not set' : room,
    );
    timetable.value = [...timetable.value, schedule];
    await _saveTimetable();
  }

  Future<void> updateClass(StudentClassSchedule updatedClass) async {
    timetable.value = [
      for (final item in timetable.value)
        if (item.id == updatedClass.id) updatedClass else item,
    ];
    await _saveTimetable();
  }

  Future<void> deleteClass(String classId) async {
    timetable.value =
        timetable.value.where((item) => item.id != classId).toList();
    await _saveTimetable();
  }

  Future<void> updateProfile(StudentProfile updatedProfile) async {
    profile.value = updatedProfile;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(updatedProfile.toJson()));
  }

  Future<void> setDarkMode(bool value) async {
    isDarkMode.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    notificationsEnabled.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, value);
  }
}
