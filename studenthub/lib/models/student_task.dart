class StudentTask {
  StudentTask({
    required this.id,
    required this.title,
    required this.subject,
    this.isCompleted = false,
    this.dueDate,
  });

  final String id;
  final String title;
  final String subject;
  final bool isCompleted;
  final DateTime? dueDate;

  StudentTask copyWith({
    String? id,
    String? title,
    String? subject,
    bool? isCompleted,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) {
    return StudentTask(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subject': subject,
      'isCompleted': isCompleted,
      if (dueDate != null) 'dueDate': dueDate!.toIso8601String(),
    };
  }

  factory StudentTask.fromJson(Map<String, dynamic> json, {int? fallbackIndex}) {
    final rawDueDate = json['dueDate'] as String?;
    return StudentTask(
      id: json['id'] as String? ??
          'task_${fallbackIndex ?? DateTime.now().microsecondsSinceEpoch}',
      title: json['title'] as String? ?? 'Untitled task',
      subject: json['subject'] as String? ?? 'General',
      isCompleted: json['isCompleted'] as bool? ?? false,
      dueDate: rawDueDate != null ? DateTime.tryParse(rawDueDate) : null,
    );
  }
}
