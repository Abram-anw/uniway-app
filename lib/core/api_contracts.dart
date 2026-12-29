/// نتيجة موحّدة لعمليات الـ Repositories والخدمات.
class ApiResult<T> {
  final T? data;
  final ApiError? error;

  const ApiResult._({this.data, this.error});

  const ApiResult.success(T data) : this._(data: data);

  const ApiResult.failure(ApiError error) : this._(error: error);

  bool get isSuccess => error == null;
  bool get isFailure => error != null;

  R when<R>({
    required R Function(T data) success,
    required R Function(ApiError error) failure,
  }) {
    if (error != null) return failure(error!);
    return success(data as T);
  }
}

class ApiError {
  final String code;
  final String message;
  final int? statusCode;

  const ApiError({
    required this.code,
    required this.message,
    this.statusCode,
  });

  @override
  String toString() => 'ApiError($code, $statusCode): $message';
}

/// عقود مسارات الـ API المستقبلية (لا يوجد اتصال فعلي في النسخة الحالية).
class ApiEndpoints {
  ApiEndpoints._();

  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';
  static const String changePassword = '/auth/change-password';

  static const String studentProfile = '/student/profile';
  static const String studentCourses = '/student/courses';
  static const String availableCourses = '/courses/available';
  static const String registerCourses = '/student/courses/register';
  static const String withdrawCourse = '/student/courses/withdraw';
  static const String studentGrades = '/student/grades';
  static const String studentLectures = '/student/lectures';

  static const String requestTypes = '/requests/types';
  static const String studentRequests = '/requests';
  static String requestDetail(String id) => '/requests/$id';
  static String requestMessages(String id) => '/requests/$id/messages';
  static const String itRequests = '/it-requests';
  static String itRequestDetail(String id) => '/it-requests/$id';
  static const String graduationRequests = '/graduation-requests';
  static String graduationRequestDetail(String id) =>
      '/graduation-requests/$id';
  static const String uploadFile = '/files/upload';

  static const String admissionApply = '/admissions/applications';
  static const String admissionTrack = '/admissions/applications/track';

  static const String notifications = '/notifications';
  static String markNotificationRead(String id) => '/notifications/$id/read';
  static const String reminders = '/reminders';
  static String toggleReminder(String id) => '/reminders/$id/subscription';

  static const String procedures = '/procedures';
  static const String procedureReport = '/procedures/reports';
  static const String campusFloors = '/campus/floors';

  static const String assistantChat = '/assistant/chat';
  static const String doctorChats = '/chats/doctors';
  static String doctorMessages(String doctorId) =>
      '/chats/doctors/$doctorId/messages';
  static const String appRating = '/feedback/rating';
}
