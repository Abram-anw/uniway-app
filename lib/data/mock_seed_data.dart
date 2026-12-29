import '../models/chat_models.dart';
import '../models/course.dart';
import '../models/it_request.dart';
import '../models/notification_item.dart';
import '../models/student_profile.dart';
import '../models/student_request.dart';
import '../theme/app_colors.dart';

/// مصدر الحقيقة الوحيد للبيانات التجريبية (Mock / Seed Data).
class MockSeedData {
  MockSeedData._();

  static final StudentProfile studentProfile = StudentProfile(
    studentId: '20210145',
    fullName: 'أبرام أنور ناجي',
    firstName: 'أبرام أنور',
    department: 'علوم الحاسب',
    level: 7,
    levelLabel: 'السابع',
    gpa: 3.74,
    completedHours: 100,
    email: 'abram.anwar@university.edu',
    phone: '01012345678',
    nationalId: '30305121234567',
    dateOfBirth: DateTime(2003, 5, 12),
    expectedGraduationYear: 2026,
    militaryEducationPassed: true,
    graduationEligible: true,
  );

  static const List<ITSupportRequest> itSupportRequests = [
    ITSupportRequest(
      id: 'IT-2026-00412',
      studentName: 'أبرام أنور ناجي',
      universityId: '20210145',
      nationalId: '30305121234567',
      mobileNumber: '01012345678',
      universityEmail: 'abram.anwar@university.edu',
      problemCategory: 'مشكلة في عرض الدرجات',
      affectedSystem: 'UMS',
      problemTitle: 'عدم ظهور درجة مقرر الشبكات',
      problemDescription:
          'عند فتح صفحة الدرجات على موقع UMS لا تظهر درجة اختبار المنتصف لمقرر CS415.',
      priority: 'متوسطة',
      preferredContactMethod: 'البريد الإلكتروني',
      createdAt: '26/12/2026',
      status: ITRequestStatus.inProgress,
      statusHistory: ['جديد', 'قيد المراجعة', 'جاري العمل عليه'],
    ),
  ];

  static const List<StudentCourse> enrolledCourses = [
    StudentCourse(
      code: 'CS401',
      name: 'هندسة البرمجيات',
      dr: 'د. محمد الغامدي',
      credits: 3,
      grade: 'A',
      gpa: 4.0,
      schedule: 'أحد · ثلاثاء 10–11:30',
      breakdown: [
        GradeAssessmentItem(label: 'حضور وأنشطة', weight: 10, earned: 9.5),
        GradeAssessmentItem(label: 'واجبات', weight: 10, earned: 8.0),
        GradeAssessmentItem(label: 'مشروع', weight: 20, earned: 18.0),
        GradeAssessmentItem(label: 'اختبار منتصف', weight: 25, earned: 22.5),
        GradeAssessmentItem(label: 'اختبار نهائي', weight: 35, earned: 31.0),
      ],
    ),
    StudentCourse(
      code: 'CS415',
      name: 'شبكات الحاسب المتقدمة',
      dr: 'د. سارة القحطاني',
      credits: 3,
      grade: 'B+',
      gpa: 3.5,
      schedule: 'اثنين · أربعاء 12–1:30',
      breakdown: [
        GradeAssessmentItem(label: 'حضور وأنشطة', weight: 10, earned: 9.0),
        GradeAssessmentItem(label: 'واجبات', weight: 10, earned: 8.5),
        GradeAssessmentItem(label: 'مشروع', weight: 20, earned: 16.0),
        GradeAssessmentItem(label: 'اختبار منتصف', weight: 25, earned: 20.5),
        GradeAssessmentItem(label: 'اختبار نهائي', weight: 35, earned: 29.0),
      ],
    ),
    StudentCourse(
      code: 'CS440',
      name: 'الذكاء الاصطناعي',
      dr: 'د. خالد العتيبي',
      credits: 3,
      schedule: 'أحد · ثلاثاء · خميس 9–10',
    ),
    StudentCourse(
      code: 'MATH301',
      name: 'الإحصاء والاحتمالات',
      dr: 'د. فاطمة البشري',
      credits: 2,
      grade: 'A-',
      gpa: 3.7,
      schedule: 'اثنين · أربعاء 8–9',
      breakdown: [
        GradeAssessmentItem(label: 'حضور وأنشطة', weight: 10, earned: 9.5),
        GradeAssessmentItem(label: 'واجبات', weight: 10, earned: 9.0),
        GradeAssessmentItem(label: 'مشروع', weight: 20, earned: 17.5),
        GradeAssessmentItem(label: 'اختبار منتصف', weight: 25, earned: 22.0),
        GradeAssessmentItem(label: 'اختبار نهائي', weight: 35, earned: 30.0),
      ],
    ),
    StudentCourse(
      code: 'CS450',
      name: 'أمن المعلومات',
      dr: 'د. يوسف الدوسري',
      credits: 3,
      schedule: 'ثلاثاء · خميس 2–3:30',
    ),
    StudentCourse(
      code: 'CS461',
      name: 'مشروع التخرج 1',
      dr: 'د. أحمد الزهراني',
      credits: 3,
      schedule: 'خميس 4–6',
    ),
  ];

  static const List<AvailableCourse> availableCourses = [
    AvailableCourse(
      code: 'CS480',
      name: 'تعلم الآلة',
      dr: 'د. نورة السبيعي',
      credits: 3,
      seats: 12,
      prereq: 'الذكاء الاصطناعي',
      level: 'السابع',
      eligible: true,
      reason: '',
    ),
    AvailableCourse(
      code: 'CS490',
      name: 'قواعد البيانات المتقدمة',
      dr: 'د. عمر المطيري',
      credits: 3,
      seats: 5,
      prereq: 'قواعد البيانات',
      level: 'السابع',
      eligible: true,
      reason: '',
    ),
    AvailableCourse(
      code: 'MATH401',
      name: 'الرياضيات التطبيقية',
      dr: 'د. هند الشهري',
      credits: 2,
      seats: 20,
      prereq: 'الإحصاء والاحتمالات',
      level: 'السادس',
      eligible: true,
      reason: '',
    ),
    AvailableCourse(
      code: 'CS471',
      name: 'معالجة اللغات الطبيعية',
      dr: 'د. رياض العسيري',
      credits: 3,
      seats: 8,
      prereq: 'الذكاء الاصطناعي',
      level: 'الثامن',
      eligible: true,
      reason: '',
    ),
    AvailableCourse(
      code: 'CS495',
      name: 'الحوسبة السحابية',
      dr: 'د. سارة القحطاني',
      credits: 3,
      seats: 0,
      prereq: 'شبكات الحاسب',
      level: 'الثامن',
      eligible: false,
      reason: 'لا توجد مقاعد متاحة',
    ),
    AvailableCourse(
      code: 'CS499',
      name: 'مشروع التخرج 2',
      dr: 'د. أحمد الزهراني',
      credits: 3,
      seats: 15,
      prereq: 'مشروع التخرج 1',
      level: 'الثامن',
      eligible: false,
      reason: 'يتطلب اجتياز مقرر مشروع التخرج 1',
    ),
  ];

  static final List<SemesterRecord> semesterHistory = [
    SemesterRecord(
      name: 'الفصل الثاني 1446',
      gpa: '3.75',
      courses: [
        enrolledCourses[0], // CS401 A
        enrolledCourses[1], // CS415 B+
      ],
    ),
    const SemesterRecord(
      name: 'الفصل الأول 1446',
      gpa: '3.82',
      courses: [
        StudentCourse(
          code: 'MATH301',
          name: 'الإحصاء والاحتمالات',
          dr: 'د. فاطمة البشري',
          credits: 2,
          grade: 'A-',
          gpa: 3.7,
          schedule: 'اثنين · أربعاء 8–9',
          breakdown: [
            GradeAssessmentItem(label: 'حضور وأنشطة', weight: 10, earned: 9.5),
            GradeAssessmentItem(label: 'واجبات', weight: 10, earned: 9.0),
            GradeAssessmentItem(label: 'مشروع', weight: 20, earned: 17.5),
            GradeAssessmentItem(
                label: 'اختبار منتصف', weight: 25, earned: 22.0),
            GradeAssessmentItem(
                label: 'اختبار نهائي', weight: 35, earned: 30.0),
          ],
        ),
        StudentCourse(
          code: 'CS320',
          name: 'نظم التشغيل',
          dr: 'د. عمر المطيري',
          credits: 3,
          grade: 'A',
          gpa: 4.0,
          schedule: 'أحد · ثلاثاء 12–1:30',
          breakdown: [
            GradeAssessmentItem(label: 'حضور وأنشطة', weight: 10, earned: 10.0),
            GradeAssessmentItem(label: 'واجبات', weight: 10, earned: 9.0),
            GradeAssessmentItem(label: 'مشروع', weight: 20, earned: 18.5),
            GradeAssessmentItem(
                label: 'اختبار منتصف', weight: 25, earned: 23.0),
            GradeAssessmentItem(
                label: 'اختبار نهائي', weight: 35, earned: 32.0),
          ],
        ),
        StudentCourse(
          code: 'CS310',
          name: 'قواعد البيانات',
          dr: 'د. نورة السبيعي',
          credits: 3,
          grade: 'B+',
          gpa: 3.5,
          schedule: 'اثنين · أربعاء 10–11:30',
          breakdown: [
            GradeAssessmentItem(label: 'حضور وأنشطة', weight: 10, earned: 8.5),
            GradeAssessmentItem(label: 'واجبات', weight: 10, earned: 8.0),
            GradeAssessmentItem(label: 'مشروع', weight: 20, earned: 17.0),
            GradeAssessmentItem(
                label: 'اختبار منتصف', weight: 25, earned: 20.0),
            GradeAssessmentItem(
                label: 'اختبار نهائي', weight: 35, earned: 29.5),
          ],
        ),
      ],
    ),
  ];

  static const List<LectureCourse> lectureCourses = [
    LectureCourse(
      code: 'CS401',
      name: 'هندسة البرمجيات',
      doctor: 'د. محمد الغامدي',
      count: 3,
      latest: '06 أكتوبر 2026 – 10:30 ص',
    ),
    LectureCourse(
      code: 'CS415',
      name: 'شبكات الحاسب المتقدمة',
      doctor: 'د. سارة القحطاني',
      count: 2,
      latest: '05 أكتوبر 2026 – 01:15 م',
    ),
    LectureCourse(
      code: 'CS440',
      name: 'الذكاء الاصطناعي',
      doctor: 'د. خالد العتيبي',
      count: 2,
      latest: '04 أكتوبر 2026 – 09:00 ص',
    ),
    LectureCourse(
      code: 'CS461',
      name: 'مشروع التخرج 1',
      doctor: 'د. أحمد الزهراني',
      count: 0,
      latest: 'لا توجد محاضرات',
    ),
  ];

  static const Map<String, List<LectureFile>> lecturesByCourse = {
    'CS401': [
      LectureFile(
        title: 'اختبارات البرمجيات',
        timestamp: '06 أكتوبر 2026 – 10:30 ص',
        type: 'PDF',
        size: '3.1 MB',
      ),
      LectureFile(
        title: 'أنماط التصميم',
        timestamp: '29 سبتمبر 2026 – 11:00 ص',
        type: 'PDF',
        size: '2.4 MB',
      ),
      LectureFile(
        title: 'معمارية النظام',
        timestamp: '22 سبتمبر 2026 – 10:45 ص',
        type: 'PPTX',
        size: '5.1 MB',
      ),
    ],
    'CS415': [
      LectureFile(
        title: 'بروتوكولات التوجيه',
        timestamp: '05 أكتوبر 2026 – 01:15 م',
        type: 'PPTX',
        size: '4.3 MB',
      ),
      LectureFile(
        title: 'أمن الشبكات',
        timestamp: '28 سبتمبر 2026 – 12:40 م',
        type: 'PDF',
        size: '2.8 MB',
      ),
    ],
    'CS440': [
      LectureFile(
        title: 'الشبكات العصبية',
        timestamp: '04 أكتوبر 2026 – 09:00 ص',
        type: 'PDF',
        size: '3.8 MB',
      ),
      LectureFile(
        title: 'خوارزميات البحث',
        timestamp: '27 سبتمبر 2026 – 09:20 ص',
        type: 'PPT',
        size: '4.2 MB',
      ),
    ],
    'CS461': [],
  };

  static final List<StudentRequestSubmission> studentSubmissions = [
    StudentRequestSubmission(
      request: studentRequestTypes
          .firstWhere((request) => request.id == 'status-certificate'),
      id: 'REQ-2025-1048',
      submittedAt: '5 يناير 2025',
      status: 'قيد المراجعة',
      progressSteps: 2,
      uploadedFiles: const {
        'status-high-school-certificate': ['high-school-cert.pdf'],
        'status-fees': ['ums-receipt-1048.pdf'],
      },
    ),
    StudentRequestSubmission(
      request: studentRequestTypes
          .firstWhere((request) => request.id == 'graduation'),
      id: 'DOC-2024-9921',
      submittedAt: '18 ديسمبر 2024',
      status: 'مكتمل',
      progressSteps: StudentRequestSubmission.totalSteps,
      uploadedFiles: const {
        'graduation-fees': ['graduation-ums-9921.pdf'],
      },
    ),
  ];

  static const List<DoctorContact> doctors = [
    DoctorContact(
      id: 'dr-ghamdi',
      name: 'د. محمد الغامدي',
      courseName: 'هندسة البرمجيات',
      unread: 2,
    ),
    DoctorContact(
      id: 'dr-qahtani',
      name: 'د. سارة القحطاني',
      courseName: 'شبكات الحاسب المتقدمة',
      unread: 0,
    ),
    DoctorContact(
      id: 'dr-otaibi',
      name: 'د. خالد العتيبي',
      courseName: 'الذكاء الاصطناعي',
      unread: 1,
    ),
    DoctorContact(
      id: 'dr-zahrani',
      name: 'د. أحمد الزهراني',
      courseName: 'مشروع التخرج 1',
      unread: 0,
    ),
  ];

  static const List<AppNotification> notifications = [
    AppNotification(
      id: 'notif-1',
      icon: 'alert',
      color: AppColors.danger,
      bg: AppColors.dangerLight,
      title: 'موعد التظلم ينتهي قريباً',
      body: 'تبقى يومان على إغلاق باب التظلم من درجات الاختبار النهائي',
      time: 'منذ ساعة',
      read: false,
      targetScreen: 'reminders',
    ),
    AppNotification(
      id: 'notif-2',
      icon: 'checkCircle',
      color: AppColors.success,
      bg: AppColors.successLight,
      title: 'تم رصد درجتك',
      body: 'تم رفع درجة الميدتيرم لمقرر هندسة البرمجيات.',
      time: 'منذ دقائق',
      read: false,
      targetScreen: 'grades',
    ),
    AppNotification(
      id: 'notif-3',
      icon: 'library',
      color: AppColors.blue,
      bg: AppColors.blueLight,
      title: 'محاضرة جديدة',
      body: 'تم رفع محاضرة اختبارات البرمجيات لمقرر هندسة البرمجيات.',
      time: 'منذ دقائق',
      read: false,
      targetScreen: 'lectures',
    ),
    AppNotification(
      id: 'notif-4',
      icon: 'calendar',
      color: AppColors.blue,
      bg: AppColors.blueLight,
      title: 'تذكير: تسجيل المقررات',
      body: 'نافذة تسجيل مقررات الفصل القادم تغلق بعد 9 أيام',
      time: 'أمس',
      read: true,
      targetScreen: 'courses',
    ),
    AppNotification(
      id: 'notif-5',
      icon: 'announce',
      color: AppColors.purple,
      bg: AppColors.purpleLight,
      title: 'إعلان من الكلية',
      body: 'سيُعقد اجتماع عام للطلاب يوم الأحد القادم في القاعة الكبرى',
      time: 'منذ يومين',
      read: true,
    ),
    AppNotification(
      id: 'notif-6',
      icon: 'file',
      color: AppColors.warning,
      bg: AppColors.warningLight,
      title: 'وثيقة جاهزة للاستلام',
      body: 'كشف الدرجات الذي طلبته متاح للمراجعة والتنزيل من UNIWAY',
      time: 'منذ 3 أيام',
      read: true,
      targetScreen: 'student-requests',
    ),
  ];

  static const List<ReminderItem> reminders = [
    ReminderItem(
      id: 'rem-appeal',
      title: 'التظلم من درجات الاختبار النهائي',
      dept: 'مراقبة الامتحانات',
      deadline: '5 يناير 2025',
      daysLeft: 2,
      subscribed: true,
      urgency: 'danger',
      procedureId: 1,
    ),
    ReminderItem(
      id: 'rem-register',
      title: 'تسجيل مواد الفصل الدراسي القادم',
      dept: 'الشؤون الأكاديمية',
      deadline: '12 يناير 2025',
      daysLeft: 9,
      subscribed: true,
      urgency: 'warning',
      procedureId: 4,
    ),
    ReminderItem(
      id: 'rem-graduation',
      title: 'طلب شهادة التخرج',
      dept: 'شؤون الطلاب',
      deadline: '21 يناير 2025',
      daysLeft: 18,
      subscribed: true,
      urgency: 'success',
      procedureId: 6,
    ),
    ReminderItem(
      id: 'rem-add-drop',
      title: 'إجراء الحذف والإضافة',
      dept: 'الشؤون الأكاديمية',
      deadline: '28 يناير 2025',
      daysLeft: 25,
      subscribed: false,
      urgency: 'success',
      procedureId: 5,
    ),
    ReminderItem(
      id: 'rem-fees',
      title: 'سداد رسوم الفصل الدراسي',
      dept: 'الشؤون المالية',
      deadline: '1 فبراير 2025',
      daysLeft: 29,
      subscribed: false,
      urgency: 'success',
    ),
  ];
}
