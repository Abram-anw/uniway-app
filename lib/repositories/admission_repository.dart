import '../core/api_contracts.dart';
import '../models/admission_application.dart';

/// عقد Repository طلبات التحاق طلاب الثانوية العامة.
abstract class AdmissionRepository {
  Future<ApiResult<AdmissionApplication>> submitApplication({
    required String fullName,
    required String nationalId,
    required String nominationCardFile,
  });

  Future<ApiResult<AdmissionApplication>> trackApplication({
    required String nationalId,
    required String applicationNumber,
    AdmissionApplication? localApplication,
  });
}

class MockAdmissionRepository implements AdmissionRepository {
  const MockAdmissionRepository();

  static AdmissionStatus resolveStatus(String applicationNumber) {
    if (applicationNumber.endsWith('124')) return AdmissionStatus.needsInfo;
    if (applicationNumber.endsWith('125')) return AdmissionStatus.accepted;
    if (applicationNumber.endsWith('126')) return AdmissionStatus.rejected;
    return AdmissionStatus.underReview;
  }

  @override
  Future<ApiResult<AdmissionApplication>> submitApplication({
    required String fullName,
    required String nationalId,
    required String nominationCardFile,
  }) async {
    if (fullName.trim().isEmpty || !RegExp(r'^\d{14}$').hasMatch(nationalId)) {
      return const ApiResult.failure(
        ApiError(
          code: 'VALIDATION_ERROR',
          statusCode: 400,
          message: 'يرجى التحقق من الاسم والرقم القومي (14 رقمًا).',
        ),
      );
    }
    final now = DateTime.now();
    final seq = (now.millisecondsSinceEpoch % 100000)
        .toString()
        .padLeft(5, '0');
    final app = AdmissionApplication(
      applicationNumber: 'APP-${now.year}-$seq',
      nationalId: nationalId,
      fullName: fullName.trim(),
      nominationCardFile: nominationCardFile,
      submittedAt:
          '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}',
      status: AdmissionStatus.underReview,
    );
    return ApiResult.success(app);
  }

  @override
  Future<ApiResult<AdmissionApplication>> trackApplication({
    required String nationalId,
    required String applicationNumber,
    AdmissionApplication? localApplication,
  }) async {
    final normalized = applicationNumber.trim().toUpperCase();
    if (normalized.endsWith('404')) {
      return const ApiResult.failure(
        ApiError(
          code: 'NOT_FOUND',
          statusCode: 404,
          message:
              'لم يتم العثور على طلب بهذه البيانات، تأكد من الرقم القومي ورقم الطلب.',
        ),
      );
    }
    if (normalized.endsWith('500')) {
      return const ApiResult.failure(
        ApiError(
          code: 'SERVER_ERROR',
          statusCode: 500,
          message: 'حدث خطأ، حاول مرة أخرى',
        ),
      );
    }
    if (localApplication != null &&
        localApplication.applicationNumber == normalized &&
        localApplication.nationalId == nationalId) {
      return ApiResult.success(localApplication);
    }
    return ApiResult.success(
      AdmissionApplication(
        applicationNumber: normalized,
        nationalId: nationalId,
        fullName: 'متقدم تجريبي',
        nominationCardFile: 'nomination-card.pdf',
        submittedAt: '06 أكتوبر 2026',
        status: resolveStatus(normalized),
      ),
    );
  }
}
