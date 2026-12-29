import 'package:flutter/material.dart';
import 'features/splash/splash_screen.dart';
import 'models/course.dart';
import 'models/it_request.dart';
import 'models/procedure.dart';
import 'models/student_request.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/high_school/hs_flow.dart';
import 'screens/student/campus_map_screen.dart';
import 'screens/student/chat_doctor_screen.dart';
import 'screens/student/chat_student_affairs_screen.dart';
import 'screens/student/chatboot_screen.dart';
import 'screens/student/courses_screen.dart';
import 'screens/student/documents_screen.dart';
import 'screens/student/grades_screen.dart';
import 'screens/student/home_screen.dart';
import 'screens/student/lectures_screen.dart';
import 'screens/student/notifications_screen.dart';
import 'screens/student/procedure_detail_screen.dart';
import 'screens/student/profile_screen.dart';
import 'screens/student/reminders_screen.dart';
import 'screens/student/search_screen.dart';
import 'screens/student/settings_support_screens.dart';
import 'screens/student/student_requests_flow.dart';
import 'state/app_state_controller.dart';
import 'theme/app_colors.dart';
import 'theme/app_icon.dart';
import 'widgets/bottom_nav.dart';

class AppRoot extends StatefulWidget {
  final AppStateController? state;
  final bool notificationsEnabled;
  final bool darkModeEnabled;
  final Future<void> Function(bool enabled) onNotificationsChanged;
  final Future<void> Function(bool enabled) onDarkModeChanged;

  const AppRoot({
    super.key,
    this.state,
    required this.notificationsEnabled,
    required this.darkModeEnabled,
    required this.onNotificationsChanged,
    required this.onDarkModeChanged,
  });

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  late final AppStateController _appState;
  late final bool _ownsState;

  String _screen = 'onboarding';
  bool _splashDone = false;

  StudentRequestType _selectedStudentRequest = studentRequestTypes.first;
  StudentRequestSubmission? _selectedStudentSubmission;
  ITSupportRequest? _selectedITRequest;
  StudentCourse? _selectedCourse;
  Procedure _selectedProcedure = allProcedures.first;
  String _selectedLectureCourse = 'CS401';
  String _selectedDoctor = 'د. سارة القحطاني';
  String _trackNationalId = '';
  String _trackApplicationNumber = '';

  // مراجع الرجوع المنطقية لكل شاشة
  String _requestDetailBack = 'student-affairs-portal';
  String _requestRequirementsBack = 'student-request-types';
  String _graduationBack = 'documents';
  String _trackBack = 'hs-entry';
  String _supportBack = 'profile';
  String _procedureBack = 'home';
  String _remindersBack = 'home';

  @override
  void initState() {
    super.initState();
    _ownsState = widget.state == null;
    _appState = widget.state ?? AppStateController();
    _appState.addListener(_onAppStateChanged);
    if (!_appState.preferencesLoaded) {
      _appState.loadPreferences();
    }
  }

  void _onAppStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _appState.removeListener(_onAppStateChanged);
    if (_ownsState) _appState.dispose();
    super.dispose();
  }

  void _go(String screen) => setState(() => _screen = screen);

  void _openStudentRequest(StudentRequestType request, {required String back}) {
    if (request.id == 'graduation') {
      setState(() {
        _graduationBack = back;
        _screen = 'graduation';
      });
      return;
    }
    setState(() {
      _selectedStudentRequest = request;
      _requestRequirementsBack = back;
      _screen = 'student-request-requirements';
    });
  }

  void _openStudentRequestById(String requestId, {required String back}) {
    final request = studentRequestTypes.firstWhere(
      (request) => request.id == requestId,
      orElse: () => studentRequestTypes.first,
    );
    _openStudentRequest(request, back: back);
  }

  void _openProcedure(int procedureId, {required String back}) {
    final proc = allProcedures.firstWhere(
      (p) => p.id == procedureId,
      orElse: () => allProcedures.first,
    );
    setState(() {
      _selectedProcedure = proc;
      _procedureBack = back;
      _screen = 'procedure-detail';
    });
  }

  void _navigateFromHome(String destination) {
    if (destination == 'quick-appeal') {
      _openStudentRequestById('grade-appeal-request', back: 'home');
    } else if (destination == 'quick-graduation') {
      setState(() {
        _graduationBack = 'home';
        _screen = 'graduation';
      });
    } else if (destination == 'reminders') {
      setState(() {
        _remindersBack = 'home';
        _screen = 'reminders';
      });
    } else {
      _go(destination);
    }
  }

  void _finishSplash() {
    if (!mounted) return;
    setState(() {
      _screen = _appState.onboardingComplete ? 'login' : 'onboarding';
      _splashDone = true;
    });
  }

  Future<void> _completeOnboarding() async {
    await _appState.completeOnboarding();
    if (!mounted) return;
    _go('login');
  }

  String? _resolveSystemBackTarget() {
    switch (_screen) {
      case 'home':
      case 'login':
      case 'onboarding':
        return null;
      case 'courses':
      case 'documents':
      case 'notifications':
      case 'profile':
      case 'search':
      case 'chatboot':
      case 'grades':
      case 'lectures':
      case 'student-affairs-portal':
      case 'doctor-chat-list':
        return 'home';
      case 'reminders':
        return _remindersBack;
      case 'procedure-detail':
        return _procedureBack;
      case 'campus-map':
        return 'procedure-detail';
      case 'course-withdraw':
        return 'courses';
      case 'grade-detail':
        return 'grades';
      case 'graduation':
        return _graduationBack;
      case 'lecture-course':
        return 'lectures';
      case 'chat-doctor':
        return 'doctor-chat-list';
      case 'chat-student-affairs':
        return 'student-request-detail';
      case 'it-request-form':
      case 'it-request-success':
      case 'it-request-detail':
        return 'student-affairs-portal';
      case 'student-settings':
      case 'app-settings':
      case 'student-rating':
      case 'student-requests':
        return 'profile';
      case 'student-support':
        return _supportBack;
      case 'account-data':
      case 'change-password':
      case 'about-app':
        return 'student-settings';
      case 'privacy-policy':
        return 'about-app';
      case 'student-request-types':
        return 'student-affairs-portal';
      case 'student-request-requirements':
        return _requestRequirementsBack;
      case 'student-request-success':
        return 'student-affairs-portal';
      case 'student-request-detail':
        return _requestDetailBack;
      case 'hs-entry':
        return 'login';
      case 'hs-form':
      case 'hs-success':
      case 'hs-status':
        return 'hs-entry';
      case 'hs-track':
        return _trackBack;
      default:
        return 'home';
    }
  }

  static const _authScreens = [
    'onboarding',
    'login',
    'hs-entry',
    'hs-form',
    'hs-success',
    'hs-track',
    'hs-status',
  ];

  static const _noTabScreens = [
    ..._authScreens,
    'course-withdraw',
    'grade-detail',
    'graduation',
    'lecture-course',
    'doctor-chat-list',
    'chat-doctor',
    'chat-student-affairs',
    'student-settings',
    'app-settings',
    'account-data',
    'change-password',
    'about-app',
    'privacy-policy',
    'student-support',
    'student-rating',
    'student-requests',
    'student-request-types',
    'student-request-requirements',
    'student-request-success',
    'student-request-detail',
    'it-request-form',
    'it-request-success',
    'it-request-detail',
    'chatboot',
    'procedure-detail',
    'campus-map',
    'reminders',
  ];

  bool get _showTabs => !_noTabScreens.contains(_screen);

  Widget? _renderTabBar() {
    if (!_showTabs) return null;
    return RoleBottomNav(
      tabs: RoleBottomNav.studentTabs,
      active: _screen,
      onChange: _go,
      showNotifDot: _appState.showUnreadIndicator,
    );
  }

  Widget _renderScreen() {
    final profile = _appState.profile;
    switch (_screen) {
      case 'onboarding':
        return OnboardingScreen(onDone: _completeOnboarding);
      case 'login':
        return LoginScreen(
          authRepository: _appState.authRepository,
          initialStudentId: _appState.rememberedStudentId,
          onRememberStudentId: _appState.setRememberedStudentId,
          onLogin: () => _go('home'),
          onHighSchool: () => _go('hs-entry'),
        );
      case 'home':
        return HomeScreen(
          onNav: _navigateFromHome,
          onOpenProcedure: (id) => _openProcedure(id, back: 'home'),
          notificationsEnabled: _appState.showUnreadIndicator,
          studentFirstName: profile.firstName,
          categoryCounts: buildHomeCategoryCounts(
            coursesCount: _appState.enrolledCourses.length,
            gradedCount: _appState.enrolledCourses
                .where((c) => c.grade != null)
                .length,
            documentsCount: studentRequestTypes.length,
            lecturesCount: totalMockLectures,
            requestsCount: _appState.studentRequests.length,
            unreadNotifications: _appState.unreadNotificationsCount,
          ),
        );
      case 'search':
        return SearchScreen(
          onBack: () => _go('home'),
          onSelectRequest: (request) =>
              _openStudentRequest(request, back: 'search'),
          onSelectProcedure: (id) => _openProcedure(id, back: 'search'),
        );
      case 'assistant':
      case 'chatboot':
        return ChatbootScreen(onBack: () => _go('home'));
      case 'reminders':
        return RemindersScreen(
          onBack: () => _go(_remindersBack),
          onNotif: () => _go('notifications'),
          reminders: _appState.reminders,
          onToggleReminder: _appState.toggleReminder,
          onOpenProcedure: (id) => _openProcedure(id, back: 'reminders'),
        );
      case 'procedure-detail':
        return ProcedureDetailScreen(
          proc: _selectedProcedure,
          onBack: () => _go(_procedureBack),
          onMap: () => _go('campus-map'),
          onRemind: _appState.subscribeReminderForProcedure,
        );
      case 'campus-map':
        return CampusMapScreen(
          proc: _selectedProcedure,
          onBack: () => _go('procedure-detail'),
        );
      case 'profile':
        return ProfileScreen(
          profile: profile,
          onNav: (dest) {
            if (dest == 'student-support') {
              setState(() {
                _supportBack = 'profile';
                _screen = 'student-support';
              });
            } else {
              _go(dest);
            }
          },
          onLogout: () => _go('login'),
        );
      case 'courses':
        return CoursesScreen(
          onNav: _go,
          enrolledCourses: _appState.enrolledCourses,
          availableCourses: _appState.availableCourses,
          onRegisterCourses: _appState.registerCourses,
        );
      case 'course-withdraw':
        return CourseWithdrawScreen(
          onBack: () => _go('courses'),
          enrolledCourses: _appState.enrolledCourses,
          withdrawnCodes: _appState.withdrawnCourseCodes,
          onWithdraw: _appState.withdrawCourse,
        );
      case 'grades':
        return GradesScreen(
          profile: profile,
          onSelectCourse: (course) {
            setState(() {
              _selectedCourse = course;
              _screen = 'grade-detail';
            });
          },
          onNav: (screen) {
            if (screen == 'grade-appeal-request') {
              _openStudentRequestById('grade-appeal-request', back: 'grades');
            } else {
              _go(screen);
            }
          },
        );
      case 'grade-detail':
        return GradeDetailScreen(
          course: _selectedCourse,
          onNav: (screen) {
            if (screen == 'grade-appeal-request') {
              _openStudentRequestById(
                'grade-appeal-request',
                back: 'grade-detail',
              );
            } else {
              _go(screen);
            }
          },
          onBack: () => _go('grades'),
        );
      case 'documents':
        return DocumentsScreen(
          onSelectRequest: (req) => _openStudentRequest(req, back: 'documents'),
          onNav: (destination) {
            if (destination == 'grade-appeal-request') {
              _openStudentRequestById(
                'grade-appeal-request',
                back: 'documents',
              );
            } else if (destination.startsWith('request:')) {
              _openStudentRequestById(
                destination.substring('request:'.length),
                back: 'documents',
              );
            } else {
              _go(destination);
            }
          },
        );
      case 'graduation':
        return GraduationScreen(
          creditHoursEligible: profile.graduationEligible,
          profile: profile,
          onBack: () => _go(_graduationBack),
          onSubmitGraduationRequest: (gradReq) async {
            final submission = await _appState.submitGraduationRequest(gradReq);
            _selectedStudentSubmission = submission;
            return submission.id;
          },
          onTrack: () {
            if (_selectedStudentSubmission == null &&
                _appState.studentRequests.isNotEmpty) {
              _selectedStudentSubmission = _appState.studentRequests.first;
            }
            setState(() {
              _requestDetailBack = 'student-requests';
              _screen = 'student-request-detail';
            });
          },
        );
      case 'lectures':
        return LecturesScreen(
          onBack: () => _go('home'),
          onSelect: (code) {
            setState(() => _selectedLectureCourse = code);
            _go('lecture-course');
          },
        );
      case 'lecture-course':
        return CourseLecturesScreen(
          courseCode: _selectedLectureCourse,
          onBack: () => _go('lectures'),
        );
      case 'doctor-chat-list':
        return StudentDoctorListScreen(
          onBack: () => _go('home'),
          onSelect: (doctor) {
            setState(() => _selectedDoctor = doctor);
            _go('chat-doctor');
          },
        );
      case 'chat-doctor':
        return ChatDoctorScreen(
          doctorName: _selectedDoctor,
          studentFirstName: profile.firstName.split(' ').first,
          onBack: () => _go('doctor-chat-list'),
        );
      case 'chat-student-affairs':
        return ChatStudentAffairsScreen(
          requestId: _selectedStudentSubmission?.id ??
              (_appState.studentRequests.isNotEmpty
                  ? _appState.studentRequests.first.id
                  : 'REQ-2025-1048'),
          onBack: () => _go('student-request-detail'),
        );
      case 'notifications':
        return NotificationsScreen(
          onBack: () => _go('home'),
          notifications: _appState.notifications,
          onMarkRead: _appState.markNotificationRead,
          onMarkAllRead: _appState.markAllNotificationsRead,
          onOpenTarget: (target) => _navigateFromHome(target),
        );
      case 'student-affairs-portal':
        return StudentAffairsPortalScreen(
          onNav: (dest) {
            if (dest == 'graduation') {
              setState(() {
                _graduationBack = 'student-affairs-portal';
                _screen = 'graduation';
              });
            } else {
              _go(dest);
            }
          },
          onNotif: () => _go('notifications'),
          submissions: _appState.studentRequests,
          itRequests: _appState.itRequests,
          onSelectSubmission: (submission) {
            setState(() {
              _selectedStudentSubmission = submission;
              _requestDetailBack = 'student-affairs-portal';
              _screen = 'student-request-detail';
            });
          },
          onSelectITRequest: (itRequest) {
            setState(() {
              _selectedITRequest = itRequest;
              _screen = 'it-request-detail';
            });
          },
        );
      case 'it-request-form':
        return ITRequestFormScreen(
          profile: profile,
          onBack: () => _go('student-affairs-portal'),
          onSubmit: ({
            required studentName,
            required universityId,
            required nationalId,
            required mobileNumber,
            required universityEmail,
            required problemCategory,
            required affectedSystem,
            required problemTitle,
            required problemDescription,
            required priority,
            required preferredContactMethod,
            attachmentFileName,
          }) async {
            final created = await _appState.submitITRequest(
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
            if (mounted) {
              setState(() {
                _selectedITRequest = created;
                _screen = 'it-request-success';
              });
            }
            return created;
          },
        );
      case 'it-request-success':
        return StudentRequestSuccessScreen(
          onTrack: () => _go('it-request-detail'),
          onBack: () => _go('student-affairs-portal'),
          requestId: _selectedITRequest?.id ?? 'IT-NEW',
        );
      case 'it-request-detail':
        final itReq = _selectedITRequest ??
            (_appState.itRequests.isNotEmpty
                ? _appState.itRequests.first
                : null);
        if (itReq == null) {
          return StudentAffairsPortalScreen(
            onNav: _go,
            submissions: _appState.studentRequests,
            itRequests: _appState.itRequests,
          );
        }
        return ITRequestDetailScreen(
          request: itReq,
          onBack: () => _go('student-affairs-portal'),
        );
      case 'student-settings':
        return StudentSettingsScreen(
          onBack: () => _go('profile'),
          onNavigate: _go,
        );
      case 'app-settings':
        return AppSettingsScreen(
          onBack: () => _go('profile'),
          notificationsEnabled: widget.notificationsEnabled,
          darkModeEnabled: widget.darkModeEnabled,
          onNotificationsChanged: widget.onNotificationsChanged,
          onDarkModeChanged: widget.onDarkModeChanged,
        );
      case 'account-data':
        return AccountDataScreen(
          onBack: () => _go('student-settings'),
          email: profile.email,
          phone: profile.phone,
          onSave: (email, phone) {
            _appState.updateContactInfo(email: email, phone: phone);
          },
        );
      case 'change-password':
        return ChangePasswordScreen(onBack: () => _go('student-settings'));
      case 'about-app':
        return AboutAppScreen(
          onBack: () => _go('student-settings'),
          onPrivacy: () => _go('privacy-policy'),
          onSupport: () {
            setState(() {
              _supportBack = 'about-app';
              _screen = 'student-support';
            });
          },
        );
      case 'privacy-policy':
        return PrivacyPolicyScreen(onBack: () => _go('about-app'));
      case 'student-support':
        return SupportScreen(onBack: () => _go(_supportBack));
      case 'student-rating':
        return AppRatingScreen(onBack: () => _go('profile'));
      case 'student-requests':
        return StudentRequestsScreen(
          onBack: () => _go('profile'),
          submissions: _appState.studentRequests,
          onSelect: (submission) {
            setState(() {
              _selectedStudentSubmission = submission;
              _requestDetailBack = 'student-requests';
              _screen = 'student-request-detail';
            });
          },
        );
      case 'student-request-types':
        return StudentRequestTypesScreen(
          onBack: () => _go('student-affairs-portal'),
          onSelect: (request) =>
              _openStudentRequest(request, back: 'student-request-types'),
        );
      case 'student-request-requirements':
        return StudentRequestRequirementsScreen(
          request: _selectedStudentRequest,
          profile: profile,
          militaryEducationPassed: profile.militaryEducationPassed,
          onBack: () => _go(_requestRequirementsBack),
          onSubmitted: (uploadedFiles) async {
            final submission = await _appState.submitStudentRequest(
              request: _selectedStudentRequest,
              uploadedFiles: uploadedFiles,
            );
            if (!mounted) return;
            setState(() {
              _selectedStudentSubmission = submission;
              _requestDetailBack = 'student-affairs-portal';
              _screen = 'student-request-success';
            });
          },
          onSubmittedWithForm: (uploadedFiles, formData) async {
            final submission = await _appState.submitStudentRequest(
              request: _selectedStudentRequest,
              uploadedFiles: uploadedFiles,
              formData: formData,
            );
            if (!mounted) return;
            setState(() {
              _selectedStudentSubmission = submission;
              _requestDetailBack = 'student-affairs-portal';
              _screen = 'student-request-success';
            });
          },
        );
      case 'student-request-success':
        return StudentRequestSuccessScreen(
          onTrack: () => _go('student-request-detail'),
          onBack: () => _go('student-affairs-portal'),
          requestId: _selectedStudentSubmission?.id ?? 'REQ-NEW',
        );
      case 'student-request-detail':
        final submission = _selectedStudentSubmission ??
            (_appState.studentRequests.isNotEmpty
                ? _appState.studentRequests.first
                : null);
        if (submission == null) {
          return StudentAffairsPortalScreen(
            onNav: _go,
            submissions: _appState.studentRequests,
          );
        }
        return StudentRequestDetailScreen(
          submission: submission,
          onBack: () => _go(_requestDetailBack),
          onChatStudentAffairs: () => _go('chat-student-affairs'),
        );
      case 'hs-entry':
        return HSApplicantEntryScreen(
          onBack: () => _go('login'),
          onApply: () => _go('hs-form'),
          onTrack: () {
            setState(() {
              _trackNationalId = '';
              _trackApplicationNumber = '';
              _trackBack = 'hs-entry';
            });
            _go('hs-track');
          },
        );
      case 'hs-form':
        return HSApplicationScreen(
          admissionRepository: _appState.admissionRepository,
          onBack: () => _go('hs-entry'),
          onApplicationCreated: _appState.saveLatestAdmission,
          onSubmitted: () => _go('hs-success'),
        );
      case 'hs-success':
        final latest = _appState.latestAdmission;
        return HSSuccessScreen(
          applicationNumber: latest?.applicationNumber ?? 'APP-2026-00123',
          onBack: () => _go('hs-entry'),
          onTrack: () {
            setState(() {
              _trackNationalId = latest?.nationalId ?? '30101011234567';
              _trackApplicationNumber =
                  latest?.applicationNumber ?? 'APP-2026-00123';
              _trackBack = 'hs-success';
            });
            _go('hs-track');
          },
        );
      case 'hs-track':
        return HSTrackScreen(
          admissionRepository: _appState.admissionRepository,
          localApplication: _appState.latestAdmission,
          initialNationalId: _trackNationalId,
          initialApplicationNumber: _trackApplicationNumber,
          onBack: () => _go(_trackBack),
          onFound: (nationalId, applicationNumber) {
            setState(() {
              _trackNationalId = nationalId;
              _trackApplicationNumber = applicationNumber;
            });
            _go('hs-status');
          },
        );
      case 'hs-status':
        return HSStatusScreen(
          applicationNumber: _trackApplicationNumber,
          application: _appState.latestAdmission,
          onReuploaded: _appState.updateAdmissionNominationCard,
          onBack: () => _go('hs-entry'),
        );
      default:
        return HomeScreen(
          onNav: _navigateFromHome,
          studentFirstName: profile.firstName,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabBar = _renderTabBar();
    final backTarget = _splashDone ? _resolveSystemBackTarget() : null;

    return PopScope(
      canPop: backTarget == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && backTarget != null) {
          _go(backTarget);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: _splashDone
            ? _renderScreen()
            : SplashScreen(onDone: _finishSplash),
        floatingActionButton: _splashDone && _screen == 'home'
            ? FloatingActionButton(
                onPressed: () => _go('chatboot'),
                tooltip: 'مساعدك الذكي',
                backgroundColor: AppColors.blue,
                foregroundColor: Colors.white,
                child: const AppIcon('chat', size: 24, color: Colors.white),
              )
            : null,
        bottomNavigationBar: _splashDone && tabBar != null
            ? SafeArea(top: false, child: tabBar)
            : null,
      ),
    );
  }
}
