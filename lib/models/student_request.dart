/// نماذج طلبات شؤون الطلاب الموحّدة مع دعم JSON serialization للاستعداد للـ Backend.
class RequestItem {
  final String id;
  final String labelAr;
  final String kind;
  final String? hintAr;
  final int maxFiles;
  final String? copiesNote;

  const RequestItem({
    required this.id,
    required this.labelAr,
    required this.kind,
    this.hintAr,
    this.maxFiles = 1,
    this.copiesNote,
  });

  bool get isUpload => kind == 'upload' || kind == 'payment_proof';

  Map<String, dynamic> toJson() => {
        'id': id,
        'labelAr': labelAr,
        'kind': kind,
        'hintAr': hintAr,
        'maxFiles': maxFiles,
        'copiesNote': copiesNote,
      };

  factory RequestItem.fromJson(Map<String, dynamic> json) => RequestItem(
        id: json['id'] as String,
        labelAr: json['labelAr'] as String,
        kind: json['kind'] as String,
        hintAr: json['hintAr'] as String?,
        maxFiles: json['maxFiles'] as int? ?? 1,
        copiesNote: json['copiesNote'] as String?,
      );
}

class StudentRequestType {
  final String id;
  final String titleAr;
  final String descriptionAr;
  final String iconName;
  final String badgeLabel;
  final List<RequestItem> items;

  const StudentRequestType({
    required this.id,
    required this.titleAr,
    required this.descriptionAr,
    required this.iconName,
    this.badgeLabel = 'طلب',
    required this.items,
  });

  Iterable<RequestItem> get uploadItems => items.where((item) => item.isUpload);
}

class StudentRequestSubmission {
  final StudentRequestType request;
  final String id;
  final String submittedAt;
  final String status;
  final int progressSteps;
  final Map<String, List<String>> uploadedFiles;

  /// نوع الهيكل: 'student_affairs' أو 'graduation'.
  final String requestKind;

  /// بيانات النموذج الموحّد أو بيانات شهادة التخرج (للتتبع والربط مع الـ Backend).
  final Map<String, dynamic> formData;

  /// سجل الحالات.
  final List<String> statusHistory;

  /// إجمالي خطوات التقدم الموحّدة بين كل الشاشات (إرسال، مراجعة، اعتماد).
  static const int totalSteps = 3;

  const StudentRequestSubmission({
    required this.request,
    required this.id,
    required this.submittedAt,
    required this.status,
    required this.progressSteps,
    this.uploadedFiles = const {},
    this.requestKind = 'student_affairs',
    this.formData = const {},
    this.statusHistory = const ['تم إرسال الطلب'],
  });

  bool get isCompleted => status == 'مكتمل';

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestTypeId': request.id,
        'requestKind': requestKind,
        'submittedAt': submittedAt,
        'status': status,
        'progressSteps': progressSteps,
        'uploadedFiles': uploadedFiles,
        'formData': formData,
        'statusHistory': statusHistory,
      };
}

/// بيانات النموذج الموحّد لكل طلبات شئون الطلاب.
class StudentAffairsFormData {
  final String studentName;
  final String universityId;
  final String nationalId;
  final String dateOfBirth;
  final String requestTypeId;
  final String requestTypeTitle;
  final String mobileNumber;
  final String? details;

  const StudentAffairsFormData({
    required this.studentName,
    required this.universityId,
    required this.nationalId,
    required this.dateOfBirth,
    required this.requestTypeId,
    required this.requestTypeTitle,
    required this.mobileNumber,
    this.details,
  });

  Map<String, dynamic> toJson() => {
        'studentName': studentName,
        'universityId': universityId,
        'nationalId': nationalId,
        'dateOfBirth': dateOfBirth,
        'requestTypeId': requestTypeId,
        'requestTypeTitle': requestTypeTitle,
        'mobileNumber': mobileNumber,
        if (details != null && details!.isNotEmpty) 'details': details,
      };
}

const bool mockMilitaryEducationPassed = true;

const List<StudentRequestType> studentRequestTypes = [
  StudentRequestType(
    id: 'military-enrollment',
    titleAr: 'طلب تجنيد',
    descriptionAr: 'للطلبة المستجدين',
    iconName: 'shield',
    items: [
      RequestItem(
        id: 'military-form',
        labelAr: 'استمارة 2 جند واستمارة 7 جند',
        kind: 'upload',
        maxFiles: 2,
      ),
      RequestItem(
          id: 'high-school-certificate',
          labelAr: 'صورة من شهادة الثانوية العامة',
          kind: 'upload'),
      RequestItem(
          id: 'national-id',
          labelAr: 'صورة من البطاقة الشخصية',
          kind: 'upload'),
      RequestItem(
          id: 'birth-certificate',
          labelAr: 'صورة من شهادة الميلاد',
          kind: 'upload'),
      RequestItem(
          id: 'personal-photo', labelAr: 'صورة شخصية 4×6', kind: 'upload'),
    ],
  ),
  StudentRequestType(
    id: 'status-certificate',
    titleAr: 'طلب بيان حالة',
    descriptionAr: 'المستندات والخطوات المطلوبة لتقديم هذا الطلب',
    iconName: 'file',
    items: [
      RequestItem(
          id: 'status-high-school-certificate',
          labelAr: 'صورة من شهادة الثانوية العامة',
          kind: 'upload'),
      RequestItem(
        id: 'status-fees',
        labelAr: 'صورة من دفع مصروفات بيان الحالة من على موقع UMS',
        kind: 'payment_proof',
      ),
    ],
  ),
  StudentRequestType(
    id: 'track-change',
    titleAr: 'طلب تعديل مسار',
    descriptionAr: 'المستندات والخطوات المطلوبة لتقديم هذا الطلب',
    iconName: 'layers',
    items: [
      RequestItem(
        id: 'track-form',
        labelAr: 'نموذج طلب تعديل المسار',
        kind: 'upload',
        hintAr: 'ارفع نسخة PDF أو صورة من النموذج الرقمي المكتمل',
      ),
      RequestItem(
        id: 'track-stamps',
        labelAr: 'خطابات الموافقة من المرشد والقسمين',
        kind: 'upload',
        hintAr: 'ارفع المستندات الموقعة إلكترونيًا إن وجدت',
      ),
      RequestItem(
        id: 'track-fees',
        labelAr: 'صورة من دفع مصروفات طلب تعديل المسار من على موقع الـ UMS',
        kind: 'payment_proof',
      ),
    ],
  ),
  StudentRequestType(
    id: 'grade-appeal-request',
    titleAr: 'طلب تظلم',
    descriptionAr: 'المستندات والخطوات المطلوبة لتقديم هذا الطلب',
    iconName: 'clipboard',
    items: [
      RequestItem(
        id: 'appeal-grade-report',
        labelAr: 'كشف الدرجات الخاص بالمادة المتظلم منها',
        kind: 'upload',
      ),
      RequestItem(
        id: 'appeal-payment',
        labelAr: 'إيصال دفع رسوم التظلم',
        kind: 'payment_proof',
      ),
    ],
  ),
  StudentRequestType(
    id: 'registration-proof',
    titleAr: 'طلب إثبات قيد',
    descriptionAr: 'المستندات والخطوات المطلوبة لتقديم هذا الطلب',
    iconName: 'idCard',
    items: [
      RequestItem(
        id: 'registration-national-id',
        labelAr: 'صورة من البطاقة الشخصية أو الهوية الجامعية',
        kind: 'upload',
      ),
      RequestItem(
        id: 'registration-fees',
        labelAr: 'صورة من دفع مصروفات طلب إثبات قيد من على موقع الـ UMS',
        kind: 'payment_proof',
      ),
    ],
  ),
  StudentRequestType(
    id: 'success-certificate',
    titleAr: 'طلب بيان نجاح',
    descriptionAr: 'المستندات والخطوات المطلوبة لتقديم هذا الطلب',
    iconName: 'star',
    items: [
      RequestItem(
        id: 'success-fees',
        labelAr: 'صورة من دفع مصروفات طلب بيان النجاح من على موقع الـ UMS',
        kind: 'payment_proof',
      ),
      RequestItem(
        id: 'military-education',
        labelAr: 'اجتياز التربية العسكرية',
        kind: 'condition',
      ),
    ],
  ),
  StudentRequestType(
    id: 'metro-card',
    titleAr: 'طلب عمل كارنيه مترو',
    descriptionAr: 'المستندات والخطوات المطلوبة لتقديم هذا الطلب',
    iconName: 'metro',
    items: [
      RequestItem(
          id: 'metro-university-id',
          labelAr: 'صورة من الهوية الجامعية',
          kind: 'upload'),
      RequestItem(
        id: 'metro-fees',
        labelAr: 'صورة من دفع مصروفات طلب كارنيه من على موقع الـ UMS',
        kind: 'payment_proof',
      ),
      RequestItem(
        id: 'metro-photos',
        labelAr: '3 صور شخصية 4×6',
        kind: 'upload',
        maxFiles: 3,
      ),
    ],
  ),
  StudentRequestType(
    id: 'graduation',
    titleAr: 'طلب شهادة التخرج',
    descriptionAr: 'المستندات والخطوات المطلوبة لتقديم هذا الطلب',
    iconName: 'award',
    items: [
      RequestItem(
        id: 'graduation-id',
        labelAr: 'صورة من الهوية الجامعية',
        kind: 'upload',
      ),
      RequestItem(
        id: 'graduation-fees',
        labelAr: 'صورة من دفع مصروفات طلب شهادة التخرج من على موقع الـ UMS',
        kind: 'payment_proof',
      ),
    ],
  ),
];
