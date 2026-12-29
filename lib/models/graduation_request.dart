/// نموذج طلب استخراج شهادة التخرج المخصّص (12 حقل + إيصال الدفع + الأهلية).
const List<String> graduationCertificateTypes = [
  'شهادة تخرج مؤقتة',
  'شهادة تخرج نهائية',
  'شهادة تخرج + بيان درجات',
  'شهادة تخرج بدل فاقد',
];

const List<String> graduationCertificateLanguages = [
  'العربية',
  'الإنجليزية',
];

const List<String> graduationRounds = [
  'الدور الأول',
  'الدور الثاني',
  'دور آخر',
];

class GraduationCertificateRequest {
  final String certificateType;
  final String certificateLanguage;
  final int certificateCount;
  final String fullName;
  final String specialization;
  final int graduationYear;
  final String graduationRound;
  final String mobileNumber;
  final String nationalId;
  final String dateOfBirth;
  final double cumulativeGpa;
  final String overallGrade;
  final String paymentReceiptFile;

  const GraduationCertificateRequest({
    required this.certificateType,
    required this.certificateLanguage,
    required this.certificateCount,
    required this.fullName,
    required this.specialization,
    required this.graduationYear,
    required this.graduationRound,
    required this.mobileNumber,
    required this.nationalId,
    required this.dateOfBirth,
    required this.cumulativeGpa,
    required this.overallGrade,
    required this.paymentReceiptFile,
  });

  Map<String, dynamic> toJson() => {
        'certificateType': certificateType,
        'certificateLanguage': certificateLanguage,
        'certificateCount': certificateCount,
        'fullName': fullName,
        'specialization': specialization,
        'graduationYear': graduationYear,
        'graduationRound': graduationRound,
        'mobileNumber': mobileNumber,
        'nationalId': nationalId,
        'dateOfBirth': dateOfBirth,
        'cumulativeGpa': cumulativeGpa,
        'overallGrade': overallGrade,
        'paymentReceiptFile': paymentReceiptFile,
      };
}
