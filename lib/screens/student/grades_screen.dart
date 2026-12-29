import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/mock_seed_data.dart';
import '../../models/course.dart';
import '../../models/student_profile.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icon.dart';
import '../../widgets/common.dart';

/// سجل الدرجات: إحصاءات موحّدة مع ProfileScreen وفصول دراسية مختلفة غير مكررة.
class GradesScreen extends StatelessWidget {
  final ValueChanged<String> onNav;
  final ValueChanged<StudentCourse>? onSelectCourse;
  final StudentProfile? profile;

  const GradesScreen({
    super.key,
    required this.onNav,
    this.onSelectCourse,
    this.profile,
  });

  @override
  Widget build(BuildContext context) {
    final activeProfile = profile ?? MockSeedData.studentProfile;
    final semesters = MockSeedData.semesterHistory;
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              color: AppColors.blue,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'سجل الدرجات',
                    style: GoogleFonts.cairo(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _stat(
                          activeProfile.gpa.toStringAsFixed(2),
                          'المعدل التراكمي',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _stat(
                          '${activeProfile.completedHours}',
                          'ساعة منجزة',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _stat('${activeProfile.level}', 'المستوى'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: semesters.map<Widget>((sem) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              sem.name,
                              style: GoogleFonts.cairo(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.text,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.softBlue,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'المعدل: ${sem.gpa}',
                                style: GoogleFonts.cairo(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.blue,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: List.generate(sem.courses.length, (i) {
                              final c = sem.courses[i];
                              final isA =
                                  c.grade != null && c.grade!.startsWith('A');
                              return Column(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      if (onSelectCourse != null) {
                                        onSelectCourse!(c);
                                      } else {
                                        onNav('grade-detail');
                                      }
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  c.name,
                                                  style: GoogleFonts.cairo(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.text,
                                                  ),
                                                ),
                                                Text(
                                                  '${c.code} · ${c.credits} ساعات',
                                                  style: GoogleFonts.cairo(
                                                    fontSize: 11,
                                                    color: AppColors.textMuted,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            margin:
                                                const EdgeInsets.only(left: 8),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: (isA
                                                      ? AppColors.success
                                                      : AppColors.blue)
                                                  .withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              c.grade ?? '-',
                                              style: GoogleFonts.cairo(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w900,
                                                color: isA
                                                    ? AppColors.success
                                                    : AppColors.blue,
                                              ),
                                            ),
                                          ),
                                          AppIcon(
                                            'chevronLeft',
                                            size: 14,
                                            color: AppColors.textMuted,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (i < sem.courses.length - 1)
                                    Divider(
                                      height: 1,
                                      color: AppColors.border,
                                      indent: 16,
                                    ),
                                ],
                              );
                            }),
                          ),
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

  Widget _stat(String val, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.center,
      child: Column(
        children: [
          Text(
            val,
            style: GoogleFonts.cairo(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

/// تفاصيل درجة مقرر محدد: تعرض اسم وكود وتفصيل تقييم المقرر المختار.
class GradeDetailScreen extends StatelessWidget {
  final ValueChanged<String> onNav;
  final VoidCallback onBack;
  final StudentCourse? course;

  const GradeDetailScreen({
    super.key,
    required this.onNav,
    required this.onBack,
    this.course,
  });

  @override
  Widget build(BuildContext context) {
    final target = course ?? MockSeedData.enrolledCourses.first;
    final items = target.breakdown.isNotEmpty
        ? target.breakdown
        : MockSeedData.enrolledCourses.first.breakdown;
    final total = items.fold(0.0, (s, i) => s + i.earned);
    final gradeLabel = target.grade ?? 'A';
    final isA = gradeLabel.startsWith('A');

    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'تفاصيل درجة المقرر',
              sub: '${target.name} · ${target.code}',
              onBack: onBack,
              trailing: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isA
                      ? (AppColors.isDarkMode
                          ? AppColors.softSuccess
                          : AppColors.successLight)
                      : AppColors.softBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  gradeLabel,
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: isA ? AppColors.success : AppColors.blue,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Text(
                          total.toStringAsFixed(total % 1 == 0 ? 0 : 1),
                          style: GoogleFonts.cairo(
                            fontSize: 40,
                            fontWeight: FontWeight.w900,
                            color: isA ? AppColors.success : AppColors.blue,
                          ),
                        ),
                        Text(
                          'المجموع الكلي من 100',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: (total / 100).clamp(0, 1),
                            minHeight: 8,
                            backgroundColor: AppColors.bg,
                            color: isA ? AppColors.success : AppColors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: List.generate(items.length, (i) {
                        final item = items[i];
                        final ratio = item.earned / item.weight;
                        final good = ratio >= 0.9;
                        return Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        item.label,
                                        style: GoogleFonts.cairo(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.text,
                                        ),
                                      ),
                                      Text(
                                        '${item.earned} / ${item.weight.toStringAsFixed(0)}',
                                        style: GoogleFonts.cairo(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: good
                                              ? AppColors.success
                                              : AppColors.blue,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: ratio.clamp(0, 1),
                                      minHeight: 6,
                                      backgroundColor: AppColors.bg,
                                      color: good
                                          ? AppColors.success
                                          : AppColors.blue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (i < items.length - 1)
                              Divider(height: 1, color: AppColors.border),
                          ],
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SecondaryButton(
                    label: 'تقديم طلب تظلم',
                    onPressed: () => onNav('grade-appeal-request'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
