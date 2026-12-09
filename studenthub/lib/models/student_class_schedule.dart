// ignore: deprecated_member_use
import 'package:flutter/material.dart';

const List<String> kWeekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String todayWeekdayName([DateTime? now]) {
  final date = now ?? DateTime.now();
  return kWeekdays[date.weekday - 1];
}

String formatMinutesOfDay(int minutes) {
  final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.period == DayPeriod.am ? 'AM' : 'PM';
  return '$hour:$minute $period';
}

class StudentClassSchedule {
  StudentClassSchedule({
    required this.id,
    required this.course,
    required this.day,
    required this.startMinutes,
    required this.endMinutes,
    required this.room,
  });

  final String id;
  final String course;
  final String day;
  final int startMinutes;
  final int endMinutes;
  final String room;

  StudentClassSchedule copyWith({
    String? id,
    String? course,
    String? day,
    int? startMinutes,
    int? endMinutes,
    String? room,
  }) {
    return StudentClassSchedule(
      id: id ?? this.id,
      course: course ?? this.course,
      day: day ?? this.day,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      room: room ?? this.room,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course': course,
      'day': day,
      'startMinutes': startMinutes,
      'endMinutes': endMinutes,
      'room': room,
    };
  }

  factory StudentClassSchedule.fromJson(
    Map<String, dynamic> json, {
    int? fallbackIndex,
  }) {
    final dayValue = json['day'] as String? ?? 'Monday';
    return StudentClassSchedule(
      id: json['id'] as String? ??
          'class_${fallbackIndex ?? DateTime.now().microsecondsSinceEpoch}',
      course: json['course'] as String? ?? 'Untitled class',
      day: kWeekdays.contains(dayValue) ? dayValue : 'Monday',
      startMinutes: json['startMinutes'] as int? ?? 540,
      endMinutes: json['endMinutes'] as int? ?? 600,
      room: json['room'] as String? ?? 'Room not set',
    );
  }
}
