import 'package:flutter/material.dart';
import '../data/mock_seed_data.dart';
import '../models/admission_application.dart';
import '../models/course.dart';
import '../models/graduation_request.dart';
import '../models/it_request.dart';
import '../models/notification_item.dart';
import '../models/procedure.dart';
import '../models/student_profile.dart';
import '../models/student_request.dart';
import '../repositories/admission_repository.dart';
import '../repositories/auth_repository.dart';
import '../repositories/requests_repository.dart';
import '../repositories/services_repository.dart';
import '../repositories/student_repository.dart';
import '../services/preferences_service.dart';
import '../theme/app_colors.dart';

/// وحدة إدارة الحالة الموحّدة للتطبيق (ChangeNotifier — بدون حزم خارجية).
/// تجمع حالة الملف الشخصي، المقررات، الطلبات، الإشعارات، التذكيرات، القبول، والتنقل.
class AppStateController extends ChangeNotifier {
  final AuthRepository authRepository;
  final StudentRepository studentRepository;
  final RequestsRepository requestsRepository;
  final AdmissionRepository admissionRepository;
  final ServicesRepository servicesRepository;
  final PreferencesService preferencesService;

  AppStateController({
    this.authRepository = const MockAuthRepository(),
    this.studentRepository = const MockStudentRepository(),
    this.requestsRepository = const MockRequestsRepository(),
    this.admissionRepository = const MockAdmissionRepository(),
    this.servicesRepository = const MockServicesRepository(),
    PreferencesService? preferencesService,
  }) : preferencesService = preferencesService ?? PreferencesService();

  // --- الإعدادات والتفضيلات ---
  bool _preferencesLoaded = false;
  bool _onboardingComplete = false;
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  String? _rememberedStudentId;

  bool get preferencesLoaded => _preferencesLoaded;
  bool get onboardingComplete => _onboardingComplete;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get darkModeEnabled => _darkModeEnabled;
  String? get rememberedStudentId => _rememberedStudentId;

  // --- بيانات الطالب والمقررات ---
  StudentProfile _profile = MockSeedData.studentProfile;
  final List<StudentCourse> _enrolledCourses =
      List.of(MockSeedData.enrolledCourses);
  final List<AvailableCourse> _availableCourses =
      List.of(MockSeedData.availableCourses);
  final Set<String> _withdrawnCourseCodes = {};

  StudentProfile get profile => _profile;
  List<StudentCourse> get enrolledCourses =>
      List.unmodifiable(_enrolledCourses);
  List<AvailableCourse> get availableCourses =>
      List.unmodifiable(_availableCourses);
  Set<String> get withdrawnCourseCodes =>
      Set.unmodifiable(_withdrawnCourseCodes);

  int get enrolledCredits =>
      _enrolledCourses.fold(0, (sum, course) => sum + course.credits);

  // --- الطلبات (شئون الطلاب + التخرج منفصلة عن طلبات IT) ---
  final List<StudentRequestSubmission> _studentRequests =
      List.of(MockSeedData.studentSubmissions);
  final List<ITSupportRequest> _itRequests =
      List.of(MockSeedData.itSupportRequests);

  List<StudentRequestSubmission> get studentRequests =>
      List.unmodifiable(_studentRequests);
  List<ITSupportRequest> get itRequests => List.unmodifiable(_itRequests);

  // --- الإشعارات والتذكيرات ---
  final List<AppNotification> _notifications =
      List.of(MockSeedData.notifications);
  final List<ReminderItem> _reminders = List.of(MockSeedData.reminders);

  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  List<ReminderItem> get reminders => List.unmodifiable(_reminders);
  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.read).length;

  bool get showUnreadIndicator =>
      _notificationsEnabled && unreadNotificationsCount > 0;

  // --- طلبات الثانوية ---
  AdmissionApplication? _latestAdmission;
  AdmissionApplication? get latestAdmission => _latestAdmission;

  // --- تحميل الإعدادات ---
  Future<void> loadPreferences() async {
    _onboardingComplete = await preferencesService.getOnboardingComplete();
    _notificationsEnabled = await preferencesService.getNotificationsEnabled();
    _darkModeEnabled = await preferencesService.getDarkModeEnabled();
    _rememberedStudentId = await preferencesService.getRememberedStudentId();
    final savedReminderIds =
        await preferencesService.getSubscribedReminderIds();
    if (savedReminderIds != null) {
      for (var i = 0; i < _reminders.length; i++) {
        _reminders[i] = _reminders[i].copyWith(
          subscribed: savedReminderIds.contains(_reminders[i].id),
        );
      }
    }
    AppColors.isDarkMode = _darkModeEnabled;
    _preferencesLoaded = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboardingComplete = true;
    await preferencesService.setOnboardingComplete(true);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    await preferencesService.setNotificationsEnabled(enabled);
    notifyListeners();
  }

  Future<void> setDarkModeEnabled(bool enabled) async {
    _darkModeEnabled = enabled;
    AppColors.isDarkMode = enabled;
    await preferencesService.setDarkModeEnabled(enabled);
    notifyListeners();
  }

  Future<void> setRememberedStudentId(String? studentId) async {
    _rememberedStudentId = studentId;
    await preferencesService.setRememberedStudentId(studentId);
    notifyListeners();
  }

  // --- تحديث بيانات الطالب ---
  void updateContactInfo({required String email, required String phone}) {
    _profile = _profile.copyWith(email: email, phone: phone);
    notifyListeners();
  }

  // --- إدارة المقررات ---
  void registerCourses(Set<String> courseCodes) {
    for (final code in courseCodes) {
      final availIndex = _availableCourses.indexWhere((c) => c.code == code);
      if (availIndex == -1) continue;
      final course = _availableCourses[availIndex];
      if (!course.eligible || course.seats <= 0) continue;
      final alreadyEnrolled = _enrolledCourses.any((c) => c.code == code);
      if (!alreadyEnrolled) {
        _enrolledCourses.add(course.toEnrolledCourse());
        _withdrawnCourseCodes.remove(code);
        final remainingSeats = course.seats - 1;
        _availableCourses[availIndex] = course.copyWith(
          seats: remainingSeats,
          eligible: remainingSeats > 0,
          reason: remainingSeats > 0 ? '' : 'لا توجد مقاعد متاحة',
        );
      }
    }
    notifyListeners();
  }

  void withdrawCourse(String courseCode) {
    if (_withdrawnCourseCodes.contains(courseCode)) return;
    _withdrawnCourseCodes.add(courseCode);
    _enrolledCourses.removeWhere((c) => c.code == courseCode);
    final availIndex =
        _availableCourses.indexWhere((c) => c.code == courseCode);
    if (availIndex != -1) {
      final c = _availableCourses[availIndex];
      _availableCourses[availIndex] = c.copyWith(
        seats: c.seats + 1,
        eligible: true,
        reason: '',
      );
    }
    notifyListeners();
  }

  // --- إدارة الطلبات (شئون الطلاب، التخرج، IT) ---
  Future<StudentRequestSubmission> submitStudentRequest({
    required StudentRequestType request,
    required Map<String, List<String>> uploadedFiles,
    StudentAffairsFormData? formData,
  }) async {
    final result = await requestsRepository.submitRequest(
      request: request,
      uploadedFiles: uploadedFiles,
      formData: formData,
    );
    final submission = result.data!;
    _studentRequests.insert(0, submission);
    notifyListeners();
    return submission;
  }

  Future<StudentRequestSubmission> submitGraduationRequest(
    GraduationCertificateRequest graduationRequest,
  ) async {
    final result = await requestsRepository.submitGraduationRequest(
      graduationRequest: graduationRequest,
    );
    final submission = result.data!;
    _studentRequests.insert(0, submission);
    notifyListeners();
    return submission;
  }

  Future<ITSupportRequest> submitITRequest({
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
    final result = await requestsRepository.submitITRequest(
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
      preferredContactMethod: preferredContactMethod,
      attachmentFileName: attachmentFileName,
    );
    final itRequest = result.data!;
    _itRequests.insert(0, itRequest);
    notifyListeners();
    return itRequest;
  }

  // --- الإشعارات والتذكيرات ---
  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx == -1 || _notifications[idx].read) return;
    _notifications[idx] = _notifications[idx].copyWith(read: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    var changed = false;
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].read) {
        _notifications[i] = _notifications[i].copyWith(read: true);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  Future<void> toggleReminder(String reminderId) async {
    final idx = _reminders.indexWhere((r) => r.id == reminderId);
    if (idx == -1) return;
    _reminders[idx] = _reminders[idx].copyWith(
      subscribed: !_reminders[idx].subscribed,
    );
    await _persistReminders();
    notifyListeners();
  }

  Future<void> subscribeReminderForProcedure(Procedure proc) async {
    final idx = _reminders.indexWhere((r) => r.procedureId == proc.id);
    if (idx != -1) {
      _reminders[idx] = _reminders[idx].copyWith(subscribed: true);
    } else {
      _reminders.add(
        ReminderItem(
          id: 'rem-proc-${proc.id}',
          title: proc.title,
          dept: proc.dept,
          deadline: proc.deadline?.date ?? 'متاح دائمًا',
          daysLeft: proc.deadline?.daysLeft ?? 14,
          subscribed: true,
          urgency: proc.deadline?.urgency ?? 'success',
          procedureId: proc.id,
        ),
      );
    }
    await _persistReminders();
    notifyListeners();
  }

  Future<void> _persistReminders() async {
    final ids = _reminders.where((r) => r.subscribed).map((r) => r.id).toSet();
    await preferencesService.setSubscribedReminderIds(ids);
  }

  // --- القبول (الثانوية العامة) ---
  void saveLatestAdmission(AdmissionApplication application) {
    _latestAdmission = application;
    notifyListeners();
  }

  void updateAdmissionNominationCard(String fileName) {
    if (_latestAdmission == null) return;
    _latestAdmission =
        _latestAdmission!.copyWith(nominationCardFile: fileName);
    notifyListeners();
  }
}
