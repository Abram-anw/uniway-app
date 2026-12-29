import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/student_request.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_icon.dart';
import '../../../widgets/common.dart';

/// شاشة نجاح إرسال الطلب مع رقم المتابعة.
class StudentRequestSuccessScreen extends StatelessWidget {
  final VoidCallback onTrack;
  final VoidCallback onBack;
  final String requestId;

  const StudentRequestSuccessScreen({
    super.key,
    required this.onTrack,
    required this.onBack,
    required this.requestId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.card,
      child: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 8,
              right: 16,
              child: InkWell(
                onTap: onBack,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.softBlue,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.center,
                  child: const AppIcon(
                    'arrowRight',
                    size: 18,
                    color: AppColors.blue,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: AppColors.isDarkMode
                          ? AppColors.softSuccess
                          : AppColors.successLight,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const AppIcon(
                      'checkCircle',
                      size: 38,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'تم إرسال طلبك بنجاح',
                    style: GoogleFonts.cairo(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: AppColors.text,
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(vertical: 16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softBlue,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      children: [
                        Text(
                          'رقم الطلب',
                          style: GoogleFonts.cairo(
                            fontSize: 10,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Text(
                          requestId,
                          style: GoogleFonts.cairo(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                    margin: const EdgeInsets.only(bottom: 22),
                    decoration: BoxDecoration(
                      color: AppColors.isDarkMode
                          ? AppColors.softSuccess
                          : AppColors.successLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'جديد',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                  PrimaryButton(label: 'تتبع الطلب', onPressed: onTrack),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// تفاصيل طلب شؤون الطلاب: خط زمني موحّد (3 مراحل)، حالة كل مستند، وتواصل مع شؤون الطلاب.
class StudentRequestDetailScreen extends StatelessWidget {
  final StudentRequestSubmission submission;
  final VoidCallback onBack;
  final VoidCallback? onChatStudentAffairs;

  const StudentRequestDetailScreen({
    super.key,
    required this.submission,
    required this.onBack,
    this.onChatStudentAffairs,
  });

  @override
  Widget build(BuildContext context) {
    const steps = ['تم إرسال الطلب', 'مراجعة المستندات', 'اعتماد الطلب'];
    final request = submission.request;
    final statusColor =
        submission.isCompleted ? AppColors.success : AppColors.warning;
    final statusBackground = submission.isCompleted
        ? (AppColors.isDarkMode
            ? AppColors.softSuccess
            : AppColors.successLight)
        : (AppColors.isDarkMode
            ? AppColors.softWarning
            : AppColors.warningLight);
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'تفاصيل الطلب',
              sub: submission.id,
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                request.titleAr,
                                style: GoogleFonts.cairo(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.text,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: statusBackground,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                submission.status,
                                style: GoogleFonts.cairo(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: statusColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'رقم الطلب: ${submission.id} · ${submission.submittedAt}',
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الخط الزمني',
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(steps.length, (i) {
                          final done = i < submission.progressSteps;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: done
                                        ? AppColors.success
                                        : AppColors.border,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: done
                                      ? const AppIcon(
                                          'check',
                                          size: 10,
                                          strokeWidth: 2.5,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  steps[i],
                                  style: GoogleFonts.cairo(
                                    fontSize: 11,
                                    color: done
                                        ? AppColors.text
                                        : AppColors.textMuted,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  if (submission.formData.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            submission.requestKind == 'graduation'
                                ? 'بيانات شهادة التخرج'
                                : 'البيانات المرسلة',
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ..._buildFormSummaryRows(submission.formData),
                        ],
                      ),
                    ),
                  ],
                  Text(
                    'المستندات والخطوات',
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...request.items.map((item) {
                    final files =
                        submission.uploadedFiles[item.id] ?? const <String>[];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  item.labelAr,
                                  style: GoogleFonts.cairo(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.text,
                                  ),
                                ),
                              ),
                              if (item.isUpload)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: files.isEmpty
                                        ? AppColors.softBlue
                                        : (AppColors.isDarkMode
                                            ? AppColors.softSuccess
                                            : AppColors.successLight),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    files.isEmpty
                                        ? 'مستند مطلوب'
                                        : 'تم الإرفاق',
                                    style: GoogleFonts.cairo(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: files.isEmpty
                                          ? AppColors.blue
                                          : AppColors.success,
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.softBlue,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'شرط',
                                    style: GoogleFonts.cairo(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.blue,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (files.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                'المرفقات: ${files.join('، ')}',
                                style: GoogleFonts.cairo(
                                  fontSize: 10,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                  if (onChatStudentAffairs != null) ...[
                    const SizedBox(height: 12),
                    PrimaryButton(
                      label: 'تواصل مع شئون الطلاب حول الطلب',
                      icon: 'chat',
                      onPressed: onChatStudentAffairs,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildFormSummaryRows(Map<String, dynamic> data) {
    const labels = {
      'studentName': 'اسم الطالب',
      'fullName': 'الاسم',
      'universityId': 'الرقم الجامعي',
      'nationalId': 'الرقم القومي',
      'dateOfBirth': 'تاريخ الميلاد',
      'mobileNumber': 'رقم الموبايل',
      'requestTypeTitle': 'نوع الطلب',
      'details': 'تفاصيل الطلب',
      'certificateType': 'نوع الشهادة',
      'certificateLanguage': 'لغة الشهادة',
      'certificateCount': 'عدد الشهادات',
      'specialization': 'التخصص',
      'graduationYear': 'سنة التخرج',
      'graduationRound': 'الدور',
      'cumulativeGpa': 'التقدير التراكمي',
      'overallGrade': 'التقدير',
    };
    return data.entries
        .where((e) =>
            labels.containsKey(e.key) &&
            e.value != null &&
            e.value.toString().isNotEmpty)
        .map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 105,
                  child: Text(
                    labels[entry.key]!,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    entry.value.toString(),
                    style: GoogleFonts.cairo(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
        .toList();
  }
}
