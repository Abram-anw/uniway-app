import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/app_constants.dart';
import '../../../models/student_request.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_icon.dart';
import '../../../widgets/common.dart';

/// سجل طلبات الطالب السابقة لشؤون الطلاب مع مؤشر تقدّم موحّد (3 مراحل).
class StudentRequestsScreen extends StatelessWidget {
  final VoidCallback onBack;
  final List<StudentRequestSubmission> submissions;
  final ValueChanged<StudentRequestSubmission> onSelect;

  const StudentRequestsScreen({
    super.key,
    required this.onBack,
    required this.submissions,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'طلباتي السابقة',
              sub: 'متابعة كل الطلبات من مكان واحد',
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: submissions.isEmpty
                    ? const [
                        EmptyState(icon: 'file', text: 'لا توجد طلبات سابقة.'),
                      ]
                    : submissions.map((submission) {
                        final isComplete = submission.isCompleted;
                        final color =
                            isComplete ? AppColors.success : AppColors.warning;
                        final bg = isComplete
                            ? (AppColors.isDarkMode
                                ? AppColors.softSuccess
                                : AppColors.successLight)
                            : (AppColors.isDarkMode
                                ? AppColors.softWarning
                                : AppColors.warningLight);
                        return InkWell(
                          onTap: () => onSelect(submission),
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            submission.request.titleAr,
                                            style: GoogleFonts.cairo(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.text,
                                            ),
                                          ),
                                          Text(
                                            '${submission.id} · ${submission.submittedAt}',
                                            style: GoogleFonts.cairo(
                                              fontSize: 11,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: bg,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        submission.status,
                                        style: GoogleFonts.cairo(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: color,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    AppIcon(
                                      'chevronLeft',
                                      size: 14,
                                      color: AppColors.textMuted,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: List.generate(
                                    StudentRequestSubmission.totalSteps,
                                    (i) {
                                      return Expanded(
                                        child: Container(
                                          height: 4,
                                          margin: EdgeInsets.only(
                                            left: i <
                                                    StudentRequestSubmission
                                                            .totalSteps -
                                                        1
                                                ? 4
                                                : 0,
                                          ),
                                          decoration: BoxDecoration(
                                            color: i < submission.progressSteps
                                                ? color
                                                : AppColors.border,
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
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

/// صفحة التواصل المباشر مع فريق الدعم.
class SupportScreen extends StatelessWidget {
  final VoidCallback onBack;
  const SupportScreen({super.key, required this.onBack});

  Future<void> _openContact(BuildContext context, Uri uri) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر فتح تطبيق التواصل. استخدم البيانات المعروضة.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'التواصل مع الدعم',
              sub: 'نحن هنا لمساعدتك',
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: AppColors.softBlue,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.blue.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'كيف يمكننا مساعدتك؟',
                          style: GoogleFonts.cairo(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.blue,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'لأي استفسار أو اقتراح أو ملاحظة، راسل فريق UNIWAY على البريد الإلكتروني أو اتصل بنا على الرقم التالي.',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            height: 1.7,
                            color: AppColors.textSub,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _SupportContactCard(
                    icon: Icons.email_outlined,
                    title: 'البريد الإلكتروني',
                    value: AppConstants.supportEmail,
                    actionLabel: 'إرسال بريد إلكتروني',
                    onTap: () => _openContact(
                      context,
                      Uri(
                        scheme: 'mailto',
                        path: AppConstants.supportEmail,
                        queryParameters: {'subject': 'التواصل مع دعم UNIWAY'},
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SupportContactCard(
                    icon: Icons.call_outlined,
                    title: 'رقم الهاتف',
                    value: AppConstants.supportPhone,
                    actionLabel: 'اتصال',
                    onTap: () => _openContact(
                      context,
                      Uri(scheme: 'tel', path: AppConstants.supportPhone),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'يسعدنا استقبال رسائلكم ومساعدتكم، وسيرد فريق الدعم في أقرب وقت ممكن.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      height: 1.6,
                      color: AppColors.textMuted,
                    ),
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

class _SupportContactCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String actionLabel;
  final VoidCallback onTap;

  const _SupportContactCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.actionLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.softBlue,
                  borderRadius: BorderRadius.circular(11),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: AppColors.blue, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    SelectableText(
                      value,
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onTap,
              icon: Icon(icon, size: 18),
              label: Text(
                actionLabel,
                style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.blue,
                side: const BorderSide(color: AppColors.blue),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// تقييم التطبيق بالنجوم مع تعليق اختياري.
class AppRatingScreen extends StatefulWidget {
  final VoidCallback onBack;
  const AppRatingScreen({super.key, required this.onBack});

  @override
  State<AppRatingScreen> createState() => _AppRatingScreenState();
}

class _AppRatingScreenState extends State<AppRatingScreen> {
  final _commentController = TextEditingController();
  int _rating = 0;
  bool _submitted = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'تقييم التطبيق',
              sub: 'شاركنا رأيك في UNIWAY',
              onBack: widget.onBack,
            ),
            Expanded(
              child: _submitted
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const AppIcon(
                              'checkCircle',
                              size: 52,
                              color: AppColors.success,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'شكرًا على تقييمك للتطبيق',
                              style: GoogleFonts.cairo(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.text,
                              ),
                            ),
                            const SizedBox(height: 18),
                            PrimaryButton(
                              label: 'العودة إلى حسابي',
                              onPressed: widget.onBack,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'ما رأيك في التطبيق؟',
                                style: GoogleFonts.cairo(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.text,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(5, (index) {
                                  final star = index + 1;
                                  return IconButton(
                                    tooltip: 'التقييم $star من 5',
                                    onPressed: () =>
                                        setState(() => _rating = star),
                                    icon: Icon(
                                      star <= _rating
                                          ? Icons.star_rounded
                                          : Icons.star_outline_rounded,
                                      color: AppColors.warning,
                                      size: 36,
                                    ),
                                  );
                                }),
                              ),
                              Text(
                                _rating == 0
                                    ? 'اختر عدد النجوم'
                                    : 'تقييمك: $_rating من 5',
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  color: AppColors.textSub,
                                ),
                              ),
                              const SizedBox(height: 20),
                              TextField(
                                controller: _commentController,
                                maxLines: 4,
                                maxLength: 300,
                                textAlign: TextAlign.right,
                                style: GoogleFonts.cairo(
                                  fontSize: 13,
                                  color: AppColors.text,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'تعليق (اختياري)',
                                  hintText: 'اكتب ملاحظتك عن التطبيق',
                                  labelStyle: GoogleFonts.cairo(
                                    fontSize: 12,
                                    color: AppColors.textSub,
                                  ),
                                  hintStyle: GoogleFonts.cairo(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                  ),
                                  filled: true,
                                  fillColor: AppColors.bg,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide:
                                        BorderSide(color: AppColors.border),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              PrimaryButton(
                                label: 'إرسال التقييم',
                                onPressed: _rating == 0
                                    ? null
                                    : () => setState(() => _submitted = true),
                              ),
                            ],
                          ),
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
