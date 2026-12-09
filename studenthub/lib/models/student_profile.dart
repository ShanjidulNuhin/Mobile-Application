class StudentProfile {
  const StudentProfile({
    this.name = 'Student Name',
    this.tagline = 'University Student',
    this.university = '',
    this.department = '',
    this.studentId = '',
    this.semester = '',
  });

  final String name;
  final String tagline;
  final String university;
  final String department;
  final String studentId;
  final String semester;

  StudentProfile copyWith({
    String? name,
    String? tagline,
    String? university,
    String? department,
    String? studentId,
    String? semester,
  }) {
    return StudentProfile(
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      university: university ?? this.university,
      department: department ?? this.department,
      studentId: studentId ?? this.studentId,
      semester: semester ?? this.semester,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'tagline': tagline,
      'university': university,
      'department': department,
      'studentId': studentId,
      'semester': semester,
    };
  }

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      name: (json['name'] as String?)?.trim().isNotEmpty == true
          ? json['name'] as String
          : 'Student Name',
      tagline: (json['tagline'] as String?)?.trim().isNotEmpty == true
          ? json['tagline'] as String
          : 'University Student',
      university: json['university'] as String? ?? '',
      department: json['department'] as String? ?? '',
      studentId: json['studentId'] as String? ?? '',
      semester: json['semester'] as String? ?? '',
    );
  }
}
