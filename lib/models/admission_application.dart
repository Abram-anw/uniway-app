/// نموذج طلب الالتحاق لطلاب الثانوية العامة.
enum AdmissionStatus {
  underReview('قيد المراجعة'),
  needsInfo('يحتاج معلومات إضافية'),
  accepted('مقبول'),
  rejected('مرفوض');

  final String labelAr;
  const AdmissionStatus(this.labelAr);
}

class AdmissionApplication {
  final String applicationNumber;
  final String nationalId;
  final String fullName;
  final String nominationCardFile;
  final String submittedAt;
  final AdmissionStatus status;

  const AdmissionApplication({
    required this.applicationNumber,
    required this.nationalId,
    required this.fullName,
    required this.nominationCardFile,
    required this.submittedAt,
    required this.status,
  });

  AdmissionApplication copyWith({
    String? nominationCardFile,
    AdmissionStatus? status,
  }) =>
      AdmissionApplication(
        applicationNumber: applicationNumber,
        nationalId: nationalId,
        fullName: fullName,
        nominationCardFile: nominationCardFile ?? this.nominationCardFile,
        submittedAt: submittedAt,
        status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'applicationNumber': applicationNumber,
        'nationalId': nationalId,
        'fullName': fullName,
        'nominationCardFile': nominationCardFile,
        'submittedAt': submittedAt,
        'status': status.name,
      };
}
