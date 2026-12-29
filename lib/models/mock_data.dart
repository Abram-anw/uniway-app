import 'package:flutter/material.dart';
import '../data/mock_seed_data.dart';
import '../theme/app_colors.dart';
import 'chat_models.dart';
export 'chat_models.dart';
export 'course.dart';
export 'notification_item.dart';

class HomeCategory {
  final String label, iconName, nav;
  final Color bg, color;
  final int count;
  const HomeCategory({
    required this.label,
    required this.iconName,
    required this.bg,
    required this.color,
    required this.count,
    required this.nav,
  });
}

final List<HomeCategory> homeCategories = [
  const HomeCategory(
    label: 'المقررات',
    iconName: 'book',
    bg: AppColors.blueLight,
    color: AppColors.blue,
    count: 6,
    nav: 'courses',
  ),
  const HomeCategory(
    label: 'الدرجات',
    iconName: 'star',
    bg: AppColors.successLight,
    color: AppColors.success,
    count: 5,
    nav: 'grades',
  ),
  const HomeCategory(
    label: 'المستندات',
    iconName: 'file',
    bg: AppColors.warningLight,
    color: AppColors.warning,
    count: 8,
    nav: 'documents',
  ),
  const HomeCategory(
    label: 'المحاضرات',
    iconName: 'library',
    bg: Color(0xFFEDE9FE),
    color: AppColors.purple,
    count: 7,
    nav: 'lectures',
  ),
  const HomeCategory(
    label: 'شئون\nالطلاب',
    iconName: 'shield',
    bg: Color(0xFFFFF1F2),
    color: Color(0xFFE11D48),
    count: 8,
    nav: 'student-affairs-portal',
  ),
  const HomeCategory(
    label: 'الإشعارات',
    iconName: 'bell',
    bg: Color(0xFFF0FDF4),
    color: Color(0xFF15803D),
    count: 3,
    nav: 'notifications',
  ),
];

class OnboardSlide {
  final String badge, title, body;
  final Color badgeBg, badgeColor, bg, accent;
  const OnboardSlide({
    required this.badge,
    required this.title,
    required this.body,
    required this.badgeBg,
    required this.badgeColor,
    required this.bg,
    required this.accent,
  });
}

final List<OnboardSlide> onboardSlides = [
  OnboardSlide(
    badge: 'مرحباً بك',
    title: 'كل إجراءاتك الجامعية\nفي مكان واحد',
    body:
        'لا مزيد من التنقل بين المكاتب. الدليل الذكي يجمع كل خدمات الجامعة بخطوات واضحة ومستندات محددة.',
    badgeBg: AppColors.blueLight,
    badgeColor: AppColors.blue,
    bg: AppColors.white,
    accent: AppColors.blue,
  ),
  const OnboardSlide(
    badge: 'تنبيهات ذكية',
    title: 'لا تفوّت أي موعد\nنهائي مهم',
    body:
        'سجّل في تذكيرات المواعيد النهائية وستصلك إشعارات قبل الموعد بالأيام التي تختارها.',
    badgeBg: AppColors.warningLight,
    badgeColor: AppColors.warning,
    bg: Color(0xFFFFFDF5),
    accent: AppColors.warning,
  ),
  const OnboardSlide(
    badge: 'مساعد ذكي',
    title: 'مساعدك الجامعي\nمتاح دائماً',
    body:
        'اسأل عن أي إجراء وسيجيبك المساعد الذكي فوراً ويوجهك إلى القسم المختص في ثوانٍ.',
    badgeBg: AppColors.successLight,
    badgeColor: AppColors.success,
    bg: Color(0xFFF5FFFA),
    accent: AppColors.success,
  ),
];

class HomeDeadline {
  final String title, dept, date, urgency;
  final int daysLeft;
  final int? procedureId;
  const HomeDeadline({
    required this.title,
    required this.dept,
    required this.date,
    required this.daysLeft,
    required this.urgency,
    this.procedureId,
  });
}

const List<HomeDeadline> homeDeadlines = [
  HomeDeadline(
    title: 'آخر موعد للتظلم من درجات الاختبار النهائي',
    dept: 'مراقبة الامتحانات',
    date: 'السبت، 5 يناير 2025',
    daysLeft: 2,
    urgency: 'danger',
    procedureId: 1,
  ),
  HomeDeadline(
    title: 'تسجيل مواد الفصل الدراسي القادم',
    dept: 'الشؤون الأكاديمية',
    date: 'الأحد، 12 يناير 2025',
    daysLeft: 9,
    urgency: 'warning',
    procedureId: 4,
  ),
  HomeDeadline(
    title: 'طلب شهادة التخرج وكشف الدرجات',
    dept: 'شؤون الطلاب',
    date: 'الثلاثاء، 21 يناير 2025',
    daysLeft: 18,
    urgency: 'success',
    procedureId: 6,
  ),
];

const List<String> assistantSuggestions = [
  'كيف أسجل مادة إضافية؟',
  'ما هي مستندات التأجيل؟',
  'كيف أقدم اعتراضاً على درجة؟',
  'متى يبدأ التسجيل للفصل القادم؟',
  'كيف أطلب شهادة التخرج؟',
  'أين أجد جدول المحاضرات؟',
];

const assistantInitialMessages = <ChatMsg>[];

const allReminders = MockSeedData.reminders;
const mockCourses = MockSeedData.enrolledCourses;
const studentLectureCourses = MockSeedData.lectureCourses;
