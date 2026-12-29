import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_university_services/models/admission_application.dart';
import 'package:smart_university_services/models/procedure.dart';
import 'package:smart_university_services/models/student_request.dart';
import 'package:smart_university_services/repositories/admission_repository.dart';
import 'package:smart_university_services/repositories/auth_repository.dart';
import 'package:smart_university_services/services/assistant_service.dart';
import 'package:smart_university_services/state/app_state_controller.dart';
import 'package:smart_university_services/theme/app_icon_paths.dart';

void main() {
  group('AuthRepository', () {
    const repo = MockAuthRepository();

    test('accepts valid student id with demo password', () async {
      final result = await repo.login(
        universityId: '20210145',
        password: '123456',
      );
      expect(result.isSuccess, isTrue);
      expect(result.data, '20210145');
    });

    test('redirects staff ids to web dashboard', () async {
      final result = await repo.login(
        universityId: 'dr102',
        password: '123456',
      );
      expect(result.isFailure, isTrue);
      expect(result.error!.code, 'STAFF_WEB_ONLY');
    });

    test('rejects invalid credentials', () async {
      final result = await repo.login(
        universityId: '20210145',
        password: 'wrong',
      );
      expect(result.isFailure, isTrue);
      expect(result.error!.code, 'INVALID_CREDENTIALS');
    });

    test('validates forgot password id', () async {
      final empty = await repo.requestPasswordReset('   ');
      expect(empty.isFailure, isTrue);
      final ok = await repo.requestPasswordReset('20210145');
      expect(ok.isSuccess, isTrue);
    });
  });

  group('AdmissionRepository', () {
    const repo = MockAdmissionRepository();

    test('submits valid high-school application and tracks local record',
        () async {
      final submit = await repo.submitApplication(
        fullName: 'سارة محمد',
        nationalId: '30201011234567',
        nominationCardFile: 'card.pdf',
      );
      expect(submit.isSuccess, isTrue);
      final app = submit.data!;
      expect(app.fullName, 'سارة محمد');
      expect(app.status, AdmissionStatus.underReview);

      final track = await repo.trackApplication(
        nationalId: '30201011234567',
        applicationNumber: app.applicationNumber,
        localApplication: app,
      );
      expect(track.isSuccess, isTrue);
      expect(track.data!.fullName, 'سارة محمد');
    });

    test('resolves mock status suffixes accurately', () {
      expect(
        MockAdmissionRepository.resolveStatus('APP-2026-00124'),
        AdmissionStatus.needsInfo,
      );
      expect(
        MockAdmissionRepository.resolveStatus('APP-2026-00125'),
        AdmissionStatus.accepted,
      );
      expect(
        MockAdmissionRepository.resolveStatus('APP-2026-00126'),
        AdmissionStatus.rejected,
      );
      expect(
        MockAdmissionRepository.resolveStatus('APP-2026-00123'),
        AdmissionStatus.underReview,
      );
    });

    test('returns not found and server errors for 404/500 suffixes', () async {
      final notFound = await repo.trackApplication(
        nationalId: '30201011234567',
        applicationNumber: 'APP-2026-00404',
      );
      expect(notFound.error!.code, 'NOT_FOUND');

      final err = await repo.trackApplication(
        nationalId: '30201011234567',
        applicationNumber: 'APP-2026-00500',
      );
      expect(err.error!.code, 'SERVER_ERROR');
    });
  });

  group('AssistantService', () {
    const service = AssistantService();

    test('returns relevant answers for keywords and exact prompts', () {
      expect(service.replyTo('عايز اعمل تظلم'), contains('تظلم'));
      expect(service.replyTo('كارنيه مترو'), contains('مترو'));
      expect(service.replyTo('طلب شهادة التخرج'), contains('شهادة التخرج'));
      expect(service.replyTo('سؤال عام'), contains('أستطيع مساعدتك'));
    });
  });

  group('AppStateController', () {
    test('registers and withdraws courses updating enrolled credits & seats',
        () async {
      SharedPreferences.setMockInitialValues({});
      final state = AppStateController();
      await state.loadPreferences();
      final initialCount = state.enrolledCourses.length;
      final initialCredits = state.enrolledCredits;

      state.registerCourses({'CS480'});
      expect(state.enrolledCourses.length, initialCount + 1);
      expect(state.enrolledCredits, initialCredits + 3);
      expect(
        state.availableCourses.firstWhere((c) => c.code == 'CS480').seats,
        11,
      );

      state.withdrawCourse('CS480');
      expect(state.enrolledCourses.length, initialCount);
      expect(state.enrolledCredits, initialCredits);
      expect(state.withdrawnCourseCodes.contains('CS480'), isTrue);
      state.dispose();
    });

    test('submits request and updates notifications and reminders persistently',
        () async {
      SharedPreferences.setMockInitialValues({});
      final state = AppStateController();
      await state.loadPreferences();
      final initialRequests = state.studentRequests.length;
      final initialUnread = state.unreadNotificationsCount;

      final submission = await state.submitStudentRequest(
        request: studentRequestTypes
            .firstWhere((r) => r.id == 'status-certificate'),
        uploadedFiles: {
          'status-high-school-certificate': ['hs.pdf'],
          'status-fees': ['fees.pdf'],
        },
      );
      expect(state.studentRequests.length, initialRequests + 1);
      expect(state.studentRequests.first.id, submission.id);

      state.markNotificationRead(state.notifications.first.id);
      expect(state.unreadNotificationsCount, initialUnread - 1);

      state.markAllNotificationsRead();
      expect(state.unreadNotificationsCount, 0);

      await state.toggleReminder('rem-fees');
      expect(
        state.reminders.firstWhere((r) => r.id == 'rem-fees').subscribed,
        isTrue,
      );

      await state.subscribeReminderForProcedure(allProcedures.first);
      expect(
        state.reminders.any((r) => r.procedureId == allProcedures.first.id),
        isTrue,
      );
      state.dispose();
    });

    test('contains icon paths for all request types and map icons', () {
      for (final req in studentRequestTypes) {
        expect(
          appIconPaths.containsKey(req.iconName),
          isTrue,
          reason: 'Missing icon path for ${req.iconName}',
        );
      }
      for (final icon in ['metro', 'mapPin', 'externalLink', 'navigation']) {
        expect(appIconPaths.containsKey(icon), isTrue);
      }
    });
  });
}
