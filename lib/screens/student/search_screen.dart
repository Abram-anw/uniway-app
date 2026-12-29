import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/mock_data.dart';
import '../../models/student_request.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icon.dart';
import '../../widgets/common.dart';

const _filters = [
  'الكل',
  'شؤون الطلاب',
  'الامتحانات',
  'الأكاديمية',
  'المكتبة',
  'الإرشاد',
];

Color _deptColor(String dept) {
  if (dept.contains('الامتحانات')) return AppColors.warning;
  if (dept.contains('الأكاديم')) return AppColors.blue;
  if (dept.contains('شؤون الطلاب')) return AppColors.success;
  if (dept.contains('المكتبة')) return const Color(0xFFE11D48);
  if (dept.contains('الإرشاد')) return AppColors.purple;
  return AppColors.blue;
}

class _SearchResult {
  final String title, dept, details, badge;
  final Color? badgeColor;
  final StudentRequestType? request;
  final int? procedureId;

  const _SearchResult({
    required this.title,
    required this.dept,
    required this.details,
    this.badge = '',
    this.badgeColor,
    this.request,
    this.procedureId,
  });
}

/// شاشة البحث عن طلبات شؤون الطلاب والإعلانات.
class SearchScreen extends StatefulWidget {
  final ValueChanged<StudentRequestType> onSelectRequest;
  final ValueChanged<int>? onSelectProcedure;
  final VoidCallback? onBack;

  const SearchScreen({
    super.key,
    required this.onSelectRequest,
    this.onSelectProcedure,
    this.onBack,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  String _activeFilter = 'الكل';

  List<_SearchResult> get _filtered {
    final results = <_SearchResult>[
      ...studentRequestTypes.map((request) {
        return _SearchResult(
          title: request.titleAr,
          dept: 'شؤون الطلاب',
          details: '${request.items.length} متطلبات وخطوات',
          badge: 'طلب',
          badgeColor: AppColors.success,
          request: request,
        );
      }),
      ...homeDeadlines.map((announcement) {
        return _SearchResult(
          title: announcement.title,
          dept: announcement.dept,
          details: announcement.date,
          badge: 'إعلان',
          badgeColor: AppColors.warning,
          procedureId: announcement.procedureId,
        );
      }),
    ];

    return results.where((result) {
      final matchFilter =
          _activeFilter == 'الكل' || result.dept.contains(_activeFilter);
      final matchQuery = _query.isEmpty ||
          result.title.contains(_query) ||
          result.dept.contains(_query) ||
          result.details.contains(_query);
      return matchFilter && matchQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            if (widget.onBack != null)
              BackHeader(
                title: 'البحث',
                sub: 'ابحث عن طلب أو إعلان',
                onBack: widget.onBack!,
              )
            else
              const SimpleAppBar(
                title: 'البحث',
                subtitle: 'ابحث عن طلب أو إعلان',
              ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              decoration: BoxDecoration(
                color: AppColors.card,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        AppIcon(
                          'search',
                          size: 17,
                          strokeWidth: 2,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            onChanged: (v) => setState(() => _query = v),
                            textAlign: TextAlign.right,
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              color: AppColors.text,
                            ),
                            decoration: InputDecoration(
                              hintText: 'ابحث عن طلب أو إعلان...',
                              hintStyle: GoogleFonts.cairo(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 32,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: _filters.map((f) {
                        final active = _activeFilter == f;
                        return Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: InkWell(
                            onTap: () => setState(() => _activeFilter = f),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: active ? AppColors.blue : AppColors.bg,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color:
                                      active ? AppColors.blue : AppColors.border,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                f,
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: active
                                      ? Colors.white
                                      : AppColors.textSub,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? const EmptyState(
                      icon: 'search',
                      text: 'لا توجد نتائج\nجرّب كلمات بحث مختلفة',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      itemCount: filtered.length + 1,
                      itemBuilder: (context, i) {
                        if (i == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              '${filtered.length} نتيجة',
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          );
                        }
                        final result = filtered[i - 1];
                        final dc = _deptColor(result.dept);
                        final badgeColor = result.badgeColor ?? AppColors.blue;
                        final canTap = result.request != null ||
                            (result.procedureId != null &&
                                widget.onSelectProcedure != null);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            onTap: !canTap
                                ? null
                                : () {
                                    if (result.request != null) {
                                      widget.onSelectRequest(result.request!);
                                    } else if (result.procedureId != null) {
                                      widget.onSelectProcedure
                                          ?.call(result.procedureId!);
                                    }
                                  },
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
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
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Wrap(
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          spacing: 8,
                                          children: [
                                            Text(
                                              result.title,
                                              style: GoogleFonts.cairo(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.text,
                                              ),
                                            ),
                                            if (result.badge.isNotEmpty)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: badgeColor.withValues(
                                                    alpha: 0.12,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Text(
                                                  result.badge,
                                                  style: GoogleFonts.cairo(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color: badgeColor,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Container(
                                              width: 6,
                                              height: 6,
                                              decoration: BoxDecoration(
                                                color: dc,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              result.dept,
                                              style: GoogleFonts.cairo(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: dc,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          result.details,
                                          style: GoogleFonts.cairo(
                                            fontSize: 11,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  AppIcon(
                                    'chevronLeft',
                                    size: 16,
                                    strokeWidth: 2,
                                    color: AppColors.textMuted,
                                  ),
                                ],
                              ),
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
  }
}
