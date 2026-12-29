/// نموذج طلبات الدعم الفني (IT) — مستقل تمامًا عن طلبات شئون الطلاب.
enum ITRequestStatus {
  newRequest('جديد'),
  underReview('قيد المراجعة'),
  inProgress('جاري العمل عليه'),
  needsInfo('يحتاج معلومات إضافية'),
  resolved('تم الحل'),
  closed('مغلق');

  final String labelAr;
  const ITRequestStatus(this.labelAr);
}

const List<String> itProblemCategories = [
  'مشكلة تسجيل الدخول',
  'مشكلة كلمة المرور',
  'مشكلة الحساب الجامعي',
  'مشكلة في التسجيل الأكاديمي',
  'مشكلة في المواد الدراسية',
  'مشكلة في عرض الدرجات',
  'مشكلة في رفع الملفات',
  'مشكلة في المحاضرات',
  'مشكلة في الإشعارات',
  'مشكلة تقنية أخرى',
];

const List<String> itAffectedSystems = [
  'UNIWAY',
  'UMS',
  'بوابة الطالب',
  'البريد الجامعي',
  'نظام المحاضرات',
  'نظام التسجيل',
  'أخرى',
];

const List<String> itPriorities = [
  'منخفضة',
  'متوسطة',
  'عالية',
  'عاجلة',
];

const List<String> itContactMethods = [
  'الهاتف',
  'البريد الإلكتروني',
];

class ITSupportRequest {
  final String id;
  final String studentName;
  final String universityId;
  final String nationalId;
  final String mobileNumber;
  final String universityEmail;
  final String problemCategory;
  final String affectedSystem;
  final String problemTitle;
  final String problemDescription;
  final String priority;
  final String? attachmentFileName;
  final String preferredContactMethod;
  final String createdAt;
  final ITRequestStatus status;
  final List<String> statusHistory;

  const ITSupportRequest({
    required this.id,
    required this.studentName,
    required this.universityId,
    required this.nationalId,
    required this.mobileNumber,
    required this.universityEmail,
    required this.problemCategory,
    required this.affectedSystem,
    required this.problemTitle,
    required this.problemDescription,
    required this.priority,
    this.attachmentFileName,
    required this.preferredContactMethod,
    required this.createdAt,
    this.status = ITRequestStatus.newRequest,
    this.statusHistory = const ['جديد'],
  });

  ITSupportRequest copyWith({
    ITRequestStatus? status,
    List<String>? statusHistory,
  }) {
    return ITSupportRequest(
      id: id,
      studentName: studentName,
      universityId: universityId,
      nationalId: nationalId,
      mobileNumber: mobileNumber,
      universityEmail: universityEmail,
      problemCategory: problemCategory,
      affectedSystem: affectedSystem,
      problemTitle: problemTitle,
      problemDescription: problemDescription,
      priority: priority,
      attachmentFileName: attachmentFileName,
      preferredContactMethod: preferredContactMethod,
      createdAt: createdAt,
      status: status ?? this.status,
      statusHistory: statusHistory ?? this.statusHistory,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentName': studentName,
        'universityId': universityId,
        'nationalId': nationalId,
        'mobileNumber': mobileNumber,
        'universityEmail': universityEmail,
        'problemCategory': problemCategory,
        'affectedSystem': affectedSystem,
        'problemTitle': problemTitle,
        'problemDescription': problemDescription,
        'priority': priority,
        'attachmentFileName': attachmentFileName,
        'preferredContactMethod': preferredContactMethod,
        'createdAt': createdAt,
        'status': status.name,
        'statusHistory': statusHistory,
      };

  factory ITSupportRequest.fromJson(Map<String, dynamic> json) =>
      ITSupportRequest(
        id: json['id'] as String,
        studentName: json['studentName'] as String,
        universityId: json['universityId'] as String,
        nationalId: json['nationalId'] as String? ?? '',
        mobileNumber: json['mobileNumber'] as String,
        universityEmail: json['universityEmail'] as String,
        problemCategory: json['problemCategory'] as String,
        affectedSystem: json['affectedSystem'] as String,
        problemTitle: json['problemTitle'] as String,
        problemDescription: json['problemDescription'] as String,
        priority: json['priority'] as String,
        attachmentFileName: json['attachmentFileName'] as String?,
        preferredContactMethod:
            json['preferredContactMethod'] as String? ?? 'البريد الإلكتروني',
        createdAt: json['createdAt'] as String,
        status: ITRequestStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => ITRequestStatus.newRequest,
        ),
        statusHistory: (json['statusHistory'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const ['جديد'],
      );
}
