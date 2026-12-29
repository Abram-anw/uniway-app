import '../core/api_contracts.dart';
import '../data/mock_seed_data.dart';
import '../models/graduation_request.dart';
import '../models/it_request.dart';
import '../models/student_request.dart';

/// عقد Repository طلبات شئون الطلاب، طلبات IT، وطلب شهادة التخرج.
abstract class RequestsRepository {
  Future<ApiResult<List<StudentRequestType>>> getRequestTypes();
  Future<ApiResult<List<StudentRequestSubmission>>> getSubmissions();
  Future<ApiResult<List<ITSupportRequest>>> getITRequests();

  Future<ApiResult<StudentRequestSubmission>> submitRequest({
    required StudentRequestType request,
    required Map<String, List<String>> uploadedFiles,
    StudentAffairsFormData? formData,
  });

  Future<ApiResult<ITSupportRequest>> submitITRequest({
    required String studentName,
    required String universityId,
    required String nationalId,
    required String mobileNumber,
    required String universityEmail,
    required String problemCategory,
    required String affectedSystem,
    required String problemTitle,
    required String problemDescription,
    required String priority,
    required String preferredContactMethod,
    String? attachmentFileName,
  });

  Future<ApiResult<StudentRequestSubmission>> submitGraduationRequest({
    required GraduationCertificateRequest graduationRequest,
  });
}

class MockRequestsRepository implements RequestsRepository {
  const MockRequestsRepository();

  String _formatDate(DateTime now) =>
      '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';

  String _randomSuffix(DateTime now) =>
      (now.millisecondsSinceEpoch % 1000000).toString().padLeft(6, '0');

  @override
  Future<ApiResult<List<StudentRequestType>>> getRequestTypes() async =>
      const ApiResult.success(studentRequestTypes);

  @override
  Future<ApiResult<List<StudentRequestSubmission>>> getSubmissions() async =>
      ApiResult.success(List.of(MockSeedData.studentSubmissions));

  @override
  Future<ApiResult<List<ITSupportRequest>>> getITRequests() async =>
      ApiResult.success(List.of(MockSeedData.itSupportRequests));

  @override
  Future<ApiResult<StudentRequestSubmission>> submitRequest({
    required StudentRequestType request,
    required Map<String, List<String>> uploadedFiles,
    StudentAffairsFormData? formData,
  }) async {
    final now = DateTime.now();
    final submission = StudentRequestSubmission(
      request: request,
      id: 'REQ-${now.year}-${_randomSuffix(now)}',
      submittedAt: _formatDate(now),
      status: 'قيد المراجعة',
      progressSteps: 1,
      requestKind: 'student_affairs',
      uploadedFiles: Map.unmodifiable(uploadedFiles),
      formData: formData?.toJson() ?? const {},
      statusHistory: const ['تم إرسال الطلب', 'قيد المراجعة'],
    );
    return ApiResult.success(submission);
  }

  @override
  Future<ApiResult<ITSupportRequest>> submitITRequest({
    required String studentName,
    required String universityId,
    required String nationalId,
    required String mobileNumber,
    required String universityEmail,
    required String problemCategory,
    required String affectedSystem,
    required String problemTitle,
    required String problemDescription,
    required String priority,
    required String preferredContactMethod,
    String? attachmentFileName,
  }) async {
    final now = DateTime.now();
    final itRequest = ITSupportRequest(
      id: 'IT-${now.year}-${_randomSuffix(now)}',
      studentName: studentName,
      universityId: universityId,
      nationalId: nationalId,
      mobileNumber: mobileNumber,
      universityEmail: universityEmail,
      problemCategory: problemCategory,
      affectedSystem: affectedSystem,
      problemTitle: problemTitle.trim(),
      problemDescription: problemDescription.trim(),
      priority: priority,
      attachmentFileName: attachmentFileName,
      preferredContactMethod: preferredContactMethod,
      createdAt: _formatDate(now),
      status: ITRequestStatus.newRequest,
      statusHistory: [ITRequestStatus.newRequest.labelAr],
    );
    return ApiResult.success(itRequest);
  }

  @override
  Future<ApiResult<StudentRequestSubmission>> submitGraduationRequest({
    required GraduationCertificateRequest graduationRequest,
  }) async {
    final now = DateTime.now();
    final gradType = studentRequestTypes.firstWhere(
      (r) => r.id == 'graduation',
    );
    final submission = StudentRequestSubmission(
      request: gradType,
      id: 'GRAD-${now.year}-${_randomSuffix(now)}',
      submittedAt: _formatDate(now),
      status: 'قيد المراجعة',
      progressSteps: 1,
      requestKind: 'graduation',
      uploadedFiles: {
        'graduation-fees': [graduationRequest.paymentReceiptFile],
      },
      formData: graduationRequest.toJson(),
      statusHistory: const ['تم إرسال الطلب', 'قيد المراجعة'],
    );
    return ApiResult.success(submission);
  }
}
