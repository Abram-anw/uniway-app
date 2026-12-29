import '../core/api_contracts.dart';

/// عقد Repository المصادقة (جاهز لاستبداله بتنفيذ HTTP عند ربط الـ Backend).
abstract class AuthRepository {
  Future<ApiResult<String>> login({
    required String universityId,
    required String password,
  });

  Future<ApiResult<void>> requestPasswordReset(String universityId);

  Future<ApiResult<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

class MockAuthRepository implements AuthRepository {
  const MockAuthRepository();

  @override
  Future<ApiResult<String>> login({
    required String universityId,
    required String password,
  }) async {
    final normalized = universityId.trim().toUpperCase();
    if (RegExp(r'^(DR|SA|AD)\d+$').hasMatch(normalized)) {
      return const ApiResult.failure(
        ApiError(
          code: 'STAFF_WEB_ONLY',
          statusCode: 403,
          message:
              'هذا الحساب مخصص لموقع الويب، يرجى استخدام لوحة التحكم على الويب.',
        ),
      );
    }
    final validId = RegExp(r'^\d+$').hasMatch(normalized);
    if (!validId || password != '123456') {
      return const ApiResult.failure(
        ApiError(
          code: 'INVALID_CREDENTIALS',
          statusCode: 401,
          message: 'بيانات الدخول غير صحيحة، حاول مرة أخرى',
        ),
      );
    }
    return ApiResult.success(normalized);
  }

  @override
  Future<ApiResult<void>> requestPasswordReset(String universityId) async {
    final normalized = universityId.trim();
    if (normalized.isEmpty) {
      return const ApiResult.failure(
        ApiError(
          code: 'EMPTY_ID',
          statusCode: 400,
          message: 'أدخل الكود الجامعي أولًا لإرسال طلب الاستعادة.',
        ),
      );
    }
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (newPassword.length < 8) {
      return const ApiResult.failure(
        ApiError(
          code: 'WEAK_PASSWORD',
          statusCode: 400,
          message: 'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل.',
        ),
      );
    }
    return const ApiResult.success(null);
  }
}
