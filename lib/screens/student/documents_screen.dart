import 'package:flutter/material.dart';
import '../../models/student_request.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common.dart';
export 'requests/graduation_certificate_screen.dart';

(Color, Color, Color) _styleForRequest(StudentRequestType req) {
  switch (req.id) {
    case 'track-change':
    case 'graduation':
      return (AppColors.purple, AppColors.purpleLight, AppColors.purple);
    case 'grade-appeal-request':
      return (
        const Color(0xFFE11D48),
        const Color(0xFFFFF1F2),
        AppColors.danger
      );
    case 'registration-proof':
      return (AppColors.success, AppColors.successLight, AppColors.success);
    case 'success-certificate':
      return (AppColors.warning, AppColors.warningLight, AppColors.warning);
    default:
      return (AppColors.blue, AppColors.blueLight, AppColors.blue);
  }
}

/// شاشة طلب المستندات والشهادات الرسمية — مربوطة بالكامل بـ studentRequestTypes.
class DocumentsScreen extends StatelessWidget {
  final ValueChanged<String>? onNav;
  final ValueChanged<StudentRequestType>? onSelectRequest;

  const DocumentsScreen({
    super.key,
    this.onNav,
    this.onSelectRequest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            const SimpleAppBar(
              title: 'المستندات',
              subtitle: 'طلب الوثائق الرسمية',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: List.generate(studentRequestTypes.length, (i) {
                        final req = studentRequestTypes[i];
                        final style = _styleForRequest(req);
                        final bg = AppColors.isDarkMode
                            ? style.$1.withValues(alpha: 0.18)
                            : style.$2;
                        return RowItem(
                          icon: req.iconName,
                          color: style.$1,
                          bg: bg,
                          title: req.titleAr,
                          sub: req.descriptionAr,
                          badge: req.badgeLabel,
                          badgeColor: style.$3,
                          divider: i < studentRequestTypes.length - 1,
                          onTap: () {
                            if (onSelectRequest != null) {
                              onSelectRequest!(req);
                              return;
                            }
                            if (req.id == 'graduation') {
                              onNav?.call('graduation');
                            } else if (req.id == 'grade-appeal-request') {
                              onNav?.call('grade-appeal-request');
                            } else {
                              onNav?.call('request:${req.id}');
                            }
                          },
                        );
                      }),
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
