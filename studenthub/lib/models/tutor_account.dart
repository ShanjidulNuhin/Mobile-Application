enum UserRole {
  admin('Admin'),
  tutor('Tutor'),
  moderator('Moderator'),
  student('Student');

  const UserRole(this.label);

  final String label;

  static UserRole? fromLabel(String? value) {
    if (value == null) return null;
    for (final role in UserRole.values) {
      if (role.label.toLowerCase() == value.toLowerCase() ||
          role.name.toLowerCase() == value.toLowerCase()) {
        return role;
      }
    }
    return null;
  }
}

class TutorAccount {
  const TutorAccount({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.country = 'Bangladesh',
    this.dialCode = '+88',
    required this.phoneNumber,
    required this.password,
    required this.education,
    required this.homeTown,
    required this.currentCity,
    required this.subjectToTeach,
    required this.hasExperience,
    this.experienceYears = '',
    this.previousInstitute = '',
    this.workDuration = '',
    this.instituteLocation = '',
    this.aboutYourself = '',
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String country;
  final String dialCode;
  final String phoneNumber;
  final String password;
  final String education;
  final String homeTown;
  final String currentCity;
  final String subjectToTeach;
  final bool hasExperience;
  final String experienceYears;
  final String previousInstitute;
  final String workDuration;
  final String instituteLocation;
  final String aboutYourself;

  String get fullName => '$firstName $lastName'.trim();

  String get formattedPhone =>
      dialCode.isEmpty ? phoneNumber : '$dialCode $phoneNumber';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'country': country,
      'dialCode': dialCode,
      'phoneNumber': phoneNumber,
      'password': password,
      'education': education,
      'homeTown': homeTown,
      'currentCity': currentCity,
      'subjectToTeach': subjectToTeach,
      'hasExperience': hasExperience,
      'experienceYears': experienceYears,
      'previousInstitute': previousInstitute,
      'workDuration': workDuration,
      'instituteLocation': instituteLocation,
      'aboutYourself': aboutYourself,
    };
  }

  factory TutorAccount.fromJson(Map<String, dynamic> json) {
    return TutorAccount(
      id: json['id'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      country: json['country'] as String? ?? 'Bangladesh',
      dialCode: json['dialCode'] as String? ?? '+88',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      password: json['password'] as String? ?? '',
      education: json['education'] as String? ?? '',
      homeTown: json['homeTown'] as String? ?? '',
      currentCity: json['currentCity'] as String? ?? '',
      subjectToTeach: json['subjectToTeach'] as String? ?? '',
      hasExperience: json['hasExperience'] as bool? ?? false,
      experienceYears: json['experienceYears'] as String? ?? '',
      previousInstitute: json['previousInstitute'] as String? ?? '',
      workDuration: json['workDuration'] as String? ?? '',
      instituteLocation: json['instituteLocation'] as String? ?? '',
      aboutYourself: json['aboutYourself'] as String? ?? '',
    );
  }
}
