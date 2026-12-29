import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/mock_seed_data.dart';
import '../../../models/it_request.dart';
import '../../../models/student_request.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_icon.dart';
import '../../../widgets/common.dart';

/// بوابة الطلبات الموحّدة: تمنح وصولًا واضحًا للأنواع الثلاثة (شئون الطلاب، IT، شهادة التخرج)
/// مع فصل قائمة طلبات IT عن طلبات الشؤون والتخرج.
class StudentAffairsPortalScreen extends StatefulWidget {
  final ValueChanged<String> onNav;
  final VoidCallback? onNotif;
  final List<StudentRequestSubmission> submissions;
  final List<ITSupportRequest> itRequests;
  final ValueChanged<StudentRequestSubmission>? onSelectSubmission;
  final ValueChanged<ITSupportRequest>? onSelectITRequest;

  const StudentAffairsPortalScreen({
    super.key,
    required this.onNav,
    this.onNotif,
    this.submissions = const [],
    this.itRequests = const [],
    this.onSelectSubmission,
    this.onSelectITRequest,
  });

  @override
  State<StudentAffairsPortalScreen> createState() =>
      _StudentAffairsPortalScreenState();
}

class _StudentAffairsPortalScreenState
    extends State<StudentAffairsPortalScreen> {
  String _tab = 'affairs';

  @override
  Widget build(BuildContext context) {
    final effectiveSubmissions = widget.submissions.isNotEmpty
        ? widget.submissions
        : MockSeedData.studentSubmissions;
    final effectiveIT = widget.itRequests.isNotEmpty
        ? widget.itRequests
        : MockSeedData.itSupportRequests;

    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            SimpleAppBar(
              title: 'طلبات شئون الطلاب',
              subtitle: 'قدّم طلبك وتابع حالته',
              showNotif: true,
              onNotif: widget.onNotif ?? () => widget.onNav('notifications'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  PrimaryButton(
                    label: 'تقديم طلب شئون طلاب',
                    icon: 'plusCircle',
                    onPressed: () => widget.onNav('student-request-types'),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickServiceButton(
                          icon: 'settings',
                          label: 'طلب دعم فني (IT)',
                          color: AppColors.blue,
                          bg: AppColors.softBlue,
                          onTap: () => widget.onNav('it-request-form'),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: _QuickServiceButton(
                          icon: 'award',
                          label: 'شهادة التخرج',
                          color: AppColors.purple,
                          bg: AppColors.isDarkMode
                              ? AppColors.softPurple
                              : AppColors.purpleLight,
                          onTap: () => widget.onNav('graduation'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // تبويب الفصل بين طلبات الشؤون والتخرج وطلبات IT
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _TabPill(
                            label:
                                'الشؤون والتخرج (${effectiveSubmissions.length})',
                            active: _tab == 'affairs',
                            onTap: () => setState(() => _tab = 'affairs'),
                          ),
                        ),
                        Expanded(
                          child: _TabPill(
                            label: 'طلبات IT (${effectiveIT.length})',
                            active: _tab == 'it',
                            onTap: () => setState(() => _tab = 'it'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_tab == 'affairs')
                    ..._buildAffairsList(effectiveSubmissions)
                  else
                    ..._buildITList(effectiveIT),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAffairsList(List<StudentRequestSubmission> items) {
    if (items.isEmpty) {
      return const [
        EmptyState(icon: 'file', text: 'لا توجد طلبات مقدمة حتى الآن'),
      ];
    }
    return items.map((r) {
      final isDone = r.isCompleted;
      final color = isDone ? AppColors.success : AppColors.warning;
      final bg = isDone
          ? (AppColors.isDarkMode
              ? AppColors.softSuccess
              : AppColors.successLight)
          : (AppColors.isDarkMode
              ? AppColors.softWarning
              : AppColors.warningLight);
      return InkWell(
        onTap: () {
          if (widget.onSelectSubmission != null) {
            widget.onSelectSubmission!(r);
          } else {
            widget.onNav('student-request-detail');
          }
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.request.titleAr,
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    Text(
                      '${r.id} · ${r.submittedAt}',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  r.status,
                  style: GoogleFonts.cairo(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              AppIcon('chevronLeft', size: 14, color: AppColors.textMuted),
            ],
          ),
        ),
      );
    }).toList();
  }

  List<Widget> _buildITList(List<ITSupportRequest> items) {
    if (items.isEmpty) {
      return const [
        EmptyState(icon: 'settings', text: 'لا توجد طلبات دعم فني حتى الآن'),
      ];
    }
    return items.map((r) {
      final color = switch (r.status) {
        ITRequestStatus.resolved || ITRequestStatus.closed => AppColors.success,
        ITRequestStatus.needsInfo => AppColors.danger,
        ITRequestStatus.inProgress ||
        ITRequestStatus.underReview =>
          AppColors.warning,
        ITRequestStatus.newRequest => AppColors.blue,
      };
      return InkWell(
        onTap: () => widget.onSelectITRequest?.call(r),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.problemTitle,
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    Text(
                      '${r.id} · ${r.affectedSystem} · ${r.priority}',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  r.status.labelAr,
                  style: GoogleFonts.cairo(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              AppIcon('chevronLeft', size: 14, color: AppColors.textMuted),
            ],
          ),
        ),
      );
    }).toList();
  }
}

class _QuickServiceButton extends StatelessWidget {
  final String icon;
  final String label;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  const _QuickServiceButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(9),
              ),
              alignment: Alignment.center,
              child: AppIcon(icon, size: 16, color: color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.cairo(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TabPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.blue : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.cairo(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : AppColors.textSub,
          ),
        ),
      ),
    );
  }
}

/// اختيار نوع الطلب المطلوب تقديمه مع بحث.
class StudentRequestTypesScreen extends StatefulWidget {
  final ValueChanged<StudentRequestType> onSelect;
  final VoidCallback onBack;
  const StudentRequestTypesScreen({
    super.key,
    required this.onSelect,
    required this.onBack,
  });

  @override
  State<StudentRequestTypesScreen> createState() =>
      _StudentRequestTypesScreenState();
}

class _StudentRequestTypesScreenState extends State<StudentRequestTypesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = studentRequestTypes
        .where((t) =>
            t.titleAr.contains(_query) || t.descriptionAr.contains(_query))
        .toList();
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'اختيار نوع الطلب',
              sub: 'حدد الخدمة المطلوبة',
              onBack: widget.onBack,
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    AppIcon(
                      'search',
                      size: 17,
                      strokeWidth: 2,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        onChanged: (v) => setState(() => _query = v),
                        textAlign: TextAlign.right,
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          color: AppColors.text,
                        ),
                        decoration: InputDecoration(
                          hintText: 'ابحث عن نوع الطلب...',
                          hintStyle: GoogleFonts.cairo(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 11),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? const EmptyState(icon: 'file', text: 'لا توجد طلبات مطابقة')
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      children: filtered.map((t) {
                        final uploadCount = t.uploadItems.length;
                        final counts = <String>[
                          if (uploadCount > 0) '$uploadCount مستندات',
                        ];
                        return InkWell(
                          onTap: () => widget.onSelect(t),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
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
                                  child: AppIcon(
                                    t.iconName,
                                    size: 20,
                                    color: AppColors.blue,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.titleAr,
                                        style: GoogleFonts.cairo(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.text,
                                        ),
                                      ),
                                      Text(
                                        t.descriptionAr,
                                        style: GoogleFonts.cairo(
                                          fontSize: 11,
                                          color: AppColors.textMuted,
                                          height: 1.5,
                                        ),
                                      ),
                                      if (counts.isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          counts.join(' • '),
                                          style: GoogleFonts.cairo(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.blue,
                                          ),
                                        ),
                                      ],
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
