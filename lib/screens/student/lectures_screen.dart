import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/mock_seed_data.dart';
import '../../models/course.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icon.dart';
import '../../widgets/common.dart';

/// شاشة المحاضرات: قائمة مقررات الفصل الحالي مع زر رجوع فعّال.
class LecturesScreen extends StatelessWidget {
  final VoidCallback onBack;
  final ValueChanged<String> onSelect;
  const LecturesScreen({
    super.key,
    required this.onBack,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    const courses = MockSeedData.lectureCourses;
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'المحاضرات',
              sub: 'مقررات الفصل الدراسي الحالي',
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: courses.map((course) {
                  return InkWell(
                    onTap: () => onSelect(course.code),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.softBlue,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: const AppIcon(
                              'library',
                              size: 20,
                              color: AppColors.blue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  course.name,
                                  style: GoogleFonts.cairo(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.text,
                                  ),
                                ),
                                Text(
                                  '${course.code} · ${course.doctor}',
                                  style: GoogleFonts.cairo(
                                    fontSize: 10,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${course.count} محاضرات · آخر محاضرة: ${course.latest}',
                                  style: GoogleFonts.cairo(
                                    fontSize: 10,
                                    color: AppColors.blue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppIcon(
                            'chevronLeft',
                            size: 15,
                            strokeWidth: 2,
                            color: AppColors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// محاضرات مقرر واحد محدد، مع بحث ومعاينة وتحميل تجريبي واضح.
class CourseLecturesScreen extends StatefulWidget {
  final String courseCode;
  final VoidCallback onBack;
  const CourseLecturesScreen({
    super.key,
    required this.courseCode,
    required this.onBack,
  });

  @override
  State<CourseLecturesScreen> createState() => _CourseLecturesScreenState();
}

class _CourseLecturesScreenState extends State<CourseLecturesScreen> {
  String _query = '';
  final Set<String> _downloaded = {};

  void _previewLecture(LectureFile lecture) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              lecture.title,
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'النوع: ${lecture.type} · الحجم: ${lecture.size}\nتاريخ الرفع: ${lecture.timestamp}',
              style: GoogleFonts.cairo(
                fontSize: 12,
                color: AppColors.textSub,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.softBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'معاينة الملف الفعلية ستُفعَّل بعد ربط مخزن المحاضرات الجامعي (Backend / Cloud Storage).',
                style: GoogleFonts.cairo(
                  fontSize: 11,
                  color: AppColors.blue,
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'إغلاق',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _downloadLecture(LectureFile lecture) {
    setState(() => _downloaded.add(lecture.title));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم حفظ "${lecture.title}" محليًا (محاكاة — لا يوجد خادم ملفات حاليًا).',
          style: GoogleFonts.cairo(fontSize: 12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const courses = MockSeedData.lectureCourses;
    final course = courses.firstWhere(
      (c) => c.code == widget.courseCode,
      orElse: () => courses.first,
    );
    final lectures = (MockSeedData.lecturesByCourse[course.code] ?? const [])
        .where((l) => l.title.contains(_query))
        .toList();

    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'محاضرات ${course.name}',
              sub: '${course.code} · ${course.doctor}',
              onBack: widget.onBack,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.card,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 11),
                child: Row(
                  children: [
                    AppIcon(
                      'search',
                      size: 15,
                      strokeWidth: 2,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: TextField(
                        onChanged: (v) => setState(() => _query = v),
                        textAlign: TextAlign.right,
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          color: AppColors.text,
                        ),
                        decoration: InputDecoration(
                          hintText: 'ابحث في عناوين المحاضرات...',
                          hintStyle: GoogleFonts.cairo(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 9),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: lectures.isEmpty
                  ? const EmptyState(
                      icon: 'library',
                      text: 'لا توجد محاضرات لهذا المقرر حاليًا',
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      children: lectures.map((l) {
                        final isPdf = l.type == 'PDF';
                        final isDownloaded = _downloaded.contains(l.title);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 13,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: isPdf
                                          ? (AppColors.isDarkMode
                                              ? AppColors.softDanger
                                              : AppColors.dangerLight)
                                          : (AppColors.isDarkMode
                                              ? AppColors.softWarning
                                              : AppColors.warningLight),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      l.type,
                                      style: GoogleFonts.cairo(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w900,
                                        color: isPdf
                                            ? AppColors.danger
                                            : AppColors.warning,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l.title,
                                          style: GoogleFonts.cairo(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.text,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          'تاريخ الرفع: ${l.timestamp}',
                                          style: GoogleFonts.cairo(
                                            fontSize: 10,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                        Text(
                                          l.size,
                                          style: GoogleFonts.cairo(
                                            fontSize: 10,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => _previewLecture(l),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.blue,
                                        side: const BorderSide(
                                          color: AppColors.blue,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(9),
                                        ),
                                      ),
                                      child: Text(
                                        'عرض',
                                        style: GoogleFonts.cairo(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: isDownloaded
                                          ? null
                                          : () => _downloadLecture(l),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isDownloaded
                                            ? AppColors.success
                                            : AppColors.blue,
                                        disabledBackgroundColor:
                                            AppColors.successLight,
                                        disabledForegroundColor:
                                            AppColors.success,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(9),
                                        ),
                                      ),
                                      child: Text(
                                        isDownloaded ? 'تم التحميل' : 'تحميل',
                                        style: GoogleFonts.cairo(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
