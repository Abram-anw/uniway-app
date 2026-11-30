import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme/app_colors.dart';
import 'theme/app_icon.dart';
import 'widgets/bottom_nav.dart';
import 'models/student_request.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/student/home_screen.dart';
import 'screens/student/search_screen.dart';
import 'screens/student/assistant_screen.dart';
import 'screens/student/chatboot_screen.dart';
import 'screens/student/reminders_screen.dart';
import 'screens/student/profile_screen.dart';
import 'screens/student/courses_screen.dart';
import 'screens/student/grades_screen.dart';
import 'screens/student/documents_screen.dart';
import 'screens/student/lectures_screen.dart';
import 'screens/student/chat_doctor_screen.dart';
import 'screens/student/notifications_screen.dart';
import 'screens/student/student_requests_flow.dart';
import 'screens/student/settings_support_screens.dart';
import 'screens/high_school/hs_flow.dart';
import 'features/splash/splash_screen.dart';

class AppRoot extends StatefulWidget {
  final bool notificationsEnabled;
  final bool darkModeEnabled;
  final Future<void> Function(bool enabled) onNotificationsChanged;
  final Future<void> Function(bool enabled) onDarkModeChanged;

  const AppRoot({
    super.key,
    required this.notificationsEnabled,
    required this.darkModeEnabled,
    required this.onNotificationsChanged,
    required this.onDarkModeChanged,
  });

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  String _screen = 'onboarding';
  bool _preferencesLoaded = false;
  String _initialScreen = 'onboarding';
  static const _onboardingCompleteKey = 'uniway_onboarding_complete';
  StudentRequestType _selectedStudentRequest = studentRequestTypes.first;
  StudentRequestSubmission? _selectedStudentSubmission;
  String _requestDetailBack = 'student-affairs-portal';
  final List<StudentRequestSubmission> _studentRequests = [
    StudentRequestSubmission(
      request: studentRequestTypes
          .firstWhere((request) => request.id == 'status-certificate'),
      id: 'REQ-1048',
      submittedAt: '5 يناير 2025',
      status: 'قيد المراجعة',
      progressSteps: 2,
    ),
    StudentRequestSubmission(
      request: studentRequestTypes
          .firstWhere((request) => request.id == 'graduation'),
      id: 'DOC-9921',
      submittedAt: '2 يناير 2025',
      status: 'مكتمل',
      progressSteps: 4,
    ),
  ];
  String _selectedLectureCourse = 'CS401';
  String _selectedDoctor = 'د. سارة القحطاني';
  String _trackNationalId = '';
  String _trackApplicationNumber = '';
  String _trackBack = 'hs-entry';
  String _graduationBack = 'documents';
  String _studentEmail = 'ahmad.alomari@university.edu';
  String _studentPhone = '+966 50 123 4567';
  String _requestRequirementsBack = 'student-request-types';

  void _go(String screen) => setState(() => _screen = screen);

  void _openStudentRequestById(String requestId, {required String back}) {
    final request =
        studentRequestTypes.firstWhere((request) => request.id == requestId);
    setState(() {
      _selectedStudentRequest = request;
      _requestRequirementsBack = back;
      _screen = 'student-request-requirements';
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
    } else {
      _go(destination);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadInitialScreen();
  }

  Future<void> _loadInitialScreen() async {
    final preferences = await SharedPreferences.getInstance();
    final onboardingComplete =
        preferences.getBool(_onboardingCompleteKey) ?? false;
    if (!mounted) return;
    setState(() {
      _initialScreen = onboardingComplete ? 'login' : 'onboarding';
    });
  }

  void _finishSplash() {
    if (!mounted) return;
    setState(() {
      _screen = _initialScreen;
      _preferencesLoaded = true;
    });
  }

  Future<void> _completeOnboarding() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_onboardingCompleteKey, true);
    if (!mounted) return;
    _go('login');
  }

  static const _authScreens = [
    'onboarding',
    'login',
    'hs-entry',
    'hs-form',
    'hs-success',
    'hs-track',
    'hs-status'
  ];

  static const _noTabScreens = [
    ..._authScreens,
    'course-withdraw',
    'grade-detail',
    'graduation',
    'lecture-course',
    'doctor-chat-list',
    'chat-doctor',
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
    'chatboot',
  ];

  bool get _showTabs => !_noTabScreens.contains(_screen);

  Widget? _renderTabBar() {
    if (!_showTabs) return null;
    return RoleBottomNav(
      tabs: RoleBottomNav.studentTabs,
      active: _screen,
      onChange: _go,
      showNotifDot: widget.notificationsEnabled,
    );
  }

  Widget _renderScreen() {
    switch (_screen) {
      case 'onboarding':
        return OnboardingScreen(onDone: _completeOnboarding);
      case 'login':
        return LoginScreen(
            onLogin: () => _go('home'), onHighSchool: () => _go('hs-entry'));
      case 'home':
        return HomeScreen(
          onNav: _navigateFromHome,
          notificationsEnabled: widget.notificationsEnabled,
        );
      case 'search':
        return SearchScreen(
          onSelectRequest: (request) {
            if (request.id == 'graduation') {
              setState(() {
                _graduationBack = 'search';
                _screen = 'graduation';
              });
            } else {
              _openStudentRequestById(request.id, back: 'search');
            }
          },
        );
      case 'assistant':
        return const AssistantScreen();
      case 'chatboot':
        return ChatbootScreen(onBack: () => _go('home'));
      case 'reminders':
        return const RemindersScreen();
      case 'profile':
        return ProfileScreen(onNav: _go, onLogout: () => _go('login'));
      case 'courses':
        return CoursesScreen(onNav: _go);
      case 'course-withdraw':
        return CourseWithdrawScreen(onBack: () => _go('courses'));
      case 'grades':
        return GradesScreen(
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
          onNav: (destination) {
            if (destination == 'grade-appeal-request') {
              _openStudentRequestById(
                'grade-appeal-request',
                back: 'documents',
              );
            } else {
              _go(destination);
            }
          },
        );
      case 'graduation':
        return GraduationScreen(onBack: () => _go(_graduationBack));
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
            courseCode: _selectedLectureCourse, onBack: () => _go('lectures'));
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
            doctorName: _selectedDoctor, onBack: () => _go('doctor-chat-list'));
      case 'notifications':
        return NotificationsScreen(onBack: () => _go('home'));
      case 'student-affairs-portal':
        return StudentAffairsPortalScreen(onNav: _go);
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
          email: _studentEmail,
          phone: _studentPhone,
          onSave: (email, phone) {
            setState(() {
              _studentEmail = email;
              _studentPhone = phone;
            });
          },
        );
      case 'change-password':
        return ChangePasswordScreen(onBack: () => _go('student-settings'));
      case 'about-app':
        return AboutAppScreen(
          onBack: () => _go('student-settings'),
          onPrivacy: () => _go('privacy-policy'),
          onSupport: () => _go('student-support'),
        );
      case 'privacy-policy':
        return PrivacyPolicyScreen(onBack: () => _go('about-app'));
      case 'student-support':
        return SupportScreen(onBack: () => _go('profile'));
      case 'student-rating':
        return AppRatingScreen(onBack: () => _go('profile'));
      case 'student-requests':
        return StudentRequestsScreen(
          onBack: () => _go('profile'),
          submissions: _studentRequests,
          onSelect: (submission) {
            setState(() {
              _selectedStudentSubmission = submission;
              _requestDetailBack = 'student-requests';
            });
            _go('student-request-detail');
          },
        );
      case 'student-request-types':
        return StudentRequestTypesScreen(
          onBack: () => _go('student-affairs-portal'),
          onSelect: (request) {
            if (request.id == 'graduation') {
              setState(() {
                _graduationBack = 'student-request-types';
                _screen = 'graduation';
              });
              return;
            }
            setState(() {
              _selectedStudentRequest = request;
              _requestRequirementsBack = 'student-request-types';
              _screen = 'student-request-requirements';
            });
          },
        );
      case 'student-request-requirements':
        return StudentRequestRequirementsScreen(
          request: _selectedStudentRequest,
          onBack: () => _go(_requestRequirementsBack),
          onSubmitted: (uploadedFiles) {
            final now = DateTime.now();
            final submission = StudentRequestSubmission(
              request: _selectedStudentRequest,
              id: 'REQ-${now.year}-${(now.millisecondsSinceEpoch % 1000000).toString().padLeft(6, '0')}',
              submittedAt:
                  '${now.day}/${now.month.toString().padLeft(2, '0')}/${now.year}',
              status: 'قيد المراجعة',
              progressSteps: 1,
              uploadedFiles: uploadedFiles,
            );
            setState(() {
              _studentRequests.insert(0, submission);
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
            requestId: _selectedStudentSubmission!.id);
      case 'student-request-detail':
        return _selectedStudentSubmission == null
            ? const SizedBox()
            : StudentRequestDetailScreen(
                submission: _selectedStudentSubmission!,
                onBack: () => _go(_requestDetailBack),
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
            onBack: () => _go('hs-entry'),
            onSubmitted: () => _go('hs-success'));
      case 'hs-success':
        return HSSuccessScreen(
            onBack: () => _go('hs-entry'),
            onTrack: () {
              setState(() {
                _trackNationalId = '30101011234567';
                _trackApplicationNumber = 'APP-2026-00123';
                _trackBack = 'hs-success';
              });
              _go('hs-track');
            });
      case 'hs-track':
        return HSTrackScreen(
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
            onBack: () => _go('hs-entry'));
      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabBar = _renderTabBar();
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: _preferencesLoaded
          ? _renderScreen()
          : SplashScreen(onDone: _finishSplash),
      floatingActionButton: _screen == 'home'
          ? FloatingActionButton(
              onPressed: () => _go('chatboot'),
              tooltip: 'مساعدك الذكي',
              backgroundColor: AppColors.blue,
              foregroundColor: Colors.white,
              child: const AppIcon('chat', size: 24, color: Colors.white),
            )
          : null,
      bottomNavigationBar:
          tabBar == null ? null : SafeArea(top: false, child: tabBar),
    );
  }
}
