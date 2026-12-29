/// نماذج المقررات، الدرجات، المحاضرات، والفصول الدراسية.
class GradeAssessmentItem {
  final String label;
  final double weight;
  final double earned;

  const GradeAssessmentItem({
    required this.label,
    required this.weight,
    required this.earned,
  });

  Map<String, dynamic> toJson() => {
        'label': label,
        'weight': weight,
        'earned': earned,
      };

  factory GradeAssessmentItem.fromJson(Map<String, dynamic> json) =>
      GradeAssessmentItem(
        label: json['label'] as String,
        weight: (json['weight'] as num).toDouble(),
        earned: (json['earned'] as num).toDouble(),
      );
}

class StudentCourse {
  final String code;
  final String name;
  final String dr;
  final String schedule;
  final String? grade;
  final double? gpa;
  final int credits;
  final List<GradeAssessmentItem> breakdown;

  const StudentCourse({
    required this.code,
    required this.name,
    required this.dr,
    required this.credits,
    this.grade,
    this.gpa,
    required this.schedule,
    this.breakdown = const [],
  });

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        'dr': dr,
        'schedule': schedule,
        'grade': grade,
        'gpa': gpa,
        'credits': credits,
        'breakdown': breakdown.map((b) => b.toJson()).toList(),
      };

  factory StudentCourse.fromJson(Map<String, dynamic> json) => StudentCourse(
        code: json['code'] as String,
        name: json['name'] as String,
        dr: json['dr'] as String,
        credits: json['credits'] as int,
        grade: json['grade'] as String?,
        gpa: (json['gpa'] as num?)?.toDouble(),
        schedule: json['schedule'] as String,
        breakdown: (json['breakdown'] as List<dynamic>? ?? const [])
            .map((e) => GradeAssessmentItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class AvailableCourse {
  final String code;
  final String name;
  final String dr;
  final String prereq;
  final String level;
  final int credits;
  final int seats;
  final bool eligible;
  final String reason;

  const AvailableCourse({
    required this.code,
    required this.name,
    required this.dr,
    required this.credits,
    required this.seats,
    required this.prereq,
    required this.level,
    required this.eligible,
    required this.reason,
  });

  AvailableCourse copyWith({int? seats, bool? eligible, String? reason}) =>
      AvailableCourse(
        code: code,
        name: name,
        dr: dr,
        credits: credits,
        seats: seats ?? this.seats,
        prereq: prereq,
        level: level,
        eligible: eligible ?? this.eligible,
        reason: reason ?? this.reason,
      );

  StudentCourse toEnrolledCourse({String schedule = 'يُحدد مع بداية الفصل'}) =>
      StudentCourse(
        code: code,
        name: name,
        dr: dr,
        credits: credits,
        schedule: schedule,
      );
}

class SemesterRecord {
  final String name;
  final String gpa;
  final List<StudentCourse> courses;

  const SemesterRecord({
    required this.name,
    required this.gpa,
    required this.courses,
  });
}

class LectureCourse {
  final String code;
  final String name;
  final String doctor;
  final int count;
  final String latest;

  const LectureCourse({
    required this.code,
    required this.name,
    required this.doctor,
    required this.count,
    required this.latest,
  });
}

class LectureFile {
  final String title;
  final String timestamp;
  final String type;
  final String size;
  final String? previewUrl;

  const LectureFile({
    required this.title,
    required this.timestamp,
    required this.type,
    required this.size,
    this.previewUrl,
  });
}
