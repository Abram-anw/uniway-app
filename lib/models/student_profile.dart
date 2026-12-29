/// نموذج ملف الطالب الموحّد — يُستخدم في الرئيسية والملف الشخصي والدرجات والطلبات.
class StudentProfile {
  final String studentId;
  final String fullName;
  final String firstName;
  final String department;
  final int level;
  final String levelLabel;
  final double gpa;
  final int completedHours;
  final String email;
  final String phone;
  final String? nationalId;
  final DateTime? dateOfBirth;
  final int? expectedGraduationYear;
  final bool militaryEducationPassed;
  final bool graduationEligible;

  const StudentProfile({
    required this.studentId,
    required this.fullName,
    required this.firstName,
    required this.department,
    required this.level,
    required this.levelLabel,
    required this.gpa,
    required this.completedHours,
    required this.email,
    required this.phone,
    this.nationalId,
    this.dateOfBirth,
    this.expectedGraduationYear,
    this.militaryEducationPassed = true,
    this.graduationEligible = true,
  });

  String get avatarLetter =>
      fullName.isNotEmpty ? fullName.characters.first : 'ط';

  String get meta => '$department · المستوى $levelLabel';

  /// يحسب التقدير العام من المعدل التراكمي (مقياس من 4.0).
  String get overallGradeLabel {
    if (gpa >= 3.6) return 'ممتاز';
    if (gpa >= 3.0) return 'جيد جداً';
    if (gpa >= 2.5) return 'جيد';
    if (gpa >= 2.0) return 'مقبول';
    return 'ضعيف';
  }

  StudentProfile copyWith({
    String? email,
    String? phone,
    int? completedHours,
    double? gpa,
    String? nationalId,
    DateTime? dateOfBirth,
    int? expectedGraduationYear,
  }) {
    return StudentProfile(
      studentId: studentId,
      fullName: fullName,
      firstName: firstName,
      department: department,
      level: level,
      levelLabel: levelLabel,
      gpa: gpa ?? this.gpa,
      completedHours: completedHours ?? this.completedHours,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      nationalId: nationalId ?? this.nationalId,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      expectedGraduationYear:
          expectedGraduationYear ?? this.expectedGraduationYear,
      militaryEducationPassed: militaryEducationPassed,
      graduationEligible: graduationEligible,
    );
  }

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'fullName': fullName,
        'firstName': firstName,
        'department': department,
        'level': level,
        'levelLabel': levelLabel,
        'gpa': gpa,
        'completedHours': completedHours,
        'email': email,
        'phone': phone,
        'nationalId': nationalId,
        'dateOfBirth': dateOfBirth?.toIso8601String(),
        'expectedGraduationYear': expectedGraduationYear,
        'militaryEducationPassed': militaryEducationPassed,
        'graduationEligible': graduationEligible,
      };

  factory StudentProfile.fromJson(Map<String, dynamic> json) => StudentProfile(
        studentId: json['studentId'] as String,
        fullName: json['fullName'] as String,
        firstName: json['firstName'] as String,
        department: json['department'] as String,
        level: json['level'] as int,
        levelLabel: json['levelLabel'] as String,
        gpa: (json['gpa'] as num).toDouble(),
        completedHours: json['completedHours'] as int,
        email: json['email'] as String,
        phone: json['phone'] as String,
        nationalId: json['nationalId'] as String?,
        dateOfBirth: json['dateOfBirth'] != null
            ? DateTime.tryParse(json['dateOfBirth'] as String)
            : null,
        expectedGraduationYear: json['expectedGraduationYear'] as int?,
        militaryEducationPassed:
            json['militaryEducationPassed'] as bool? ?? true,
        graduationEligible: json['graduationEligible'] as bool? ?? true,
      );
}

extension _FirstChar on String {
  Iterable<String> get characters sync* {
    for (final rune in runes) {
      yield String.fromCharCode(rune);
    }
  }
}
