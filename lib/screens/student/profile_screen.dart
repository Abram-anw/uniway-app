import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/mock_seed_data.dart';
import '../../models/student_profile.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icon.dart';

class _MenuDef {
  final String icon, label, sub, nav;
  final Color color;
  const _MenuDef(this.icon, this.label, this.sub, this.color, this.nav);
}

/// شاشة الملف الشخصي للطالب — مرتبطة بالـ StudentProfile الموحّد.
class ProfileScreen extends StatefulWidget {
  final ValueChanged<String> onNav;
  final VoidCallback onLogout;
  final StudentProfile? profile;

  const ProfileScreen({
    super.key,
    required this.onNav,
    required this.onLogout,
    this.profile,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _confirmLogout = false;

  static const _menuItems = [
    _MenuDef('file', 'طلباتي السابقة', 'متابعة تفاصيل الطلبات المقدمة',
        AppColors.blue, 'student-requests'),
    _MenuDef('settings', 'تحديث بيانات',
        'بيانات الحساب وكلمة المرور ومعلومات التطبيق', AppColors.warning,
        'student-settings'),
    _MenuDef('settings', 'الإعدادات', 'إشعارات التطبيق ومظهره',
        AppColors.blueMid, 'app-settings'),
    _MenuDef('mail', 'التواصل مع الدعم', 'الإبلاغ عن مشكلة أو طلب مساعدة',
        AppColors.success, 'student-support'),
    _MenuDef('star', 'تقييم التطبيق', 'شاركنا رأيك عن التطبيق',
        AppColors.purple, 'student-rating'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = widget.profile ?? MockSeedData.studentProfile;
    final stats = [
      ('رقم الطالب', p.studentId),
      ('المعدل التراكمي', p.gpa.toStringAsFixed(2)),
      ('الساعات المنجزة', '${p.completedHours}'),
    ];
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              color: AppColors.blue,
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.4),
                        width: 3,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      p.avatarLetter,
                      style: GoogleFonts.cairo(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    p.fullName,
                    style: GoogleFonts.cairo(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    p.meta,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: stats.map((s) {
                        return Expanded(
                          child: Column(
                            children: [
                              Text(
                                s.$2,
                                style: GoogleFonts.cairo(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                s.$1,
                                style: GoogleFonts.cairo(
                                  fontSize: 10,
                                  color: Colors.white.withValues(alpha: 0.65),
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
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  InkWell(
                    onTap: () => widget.onNav('student-support'),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.softBlue,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.blue.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.blue,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: const AppIcon(
                              'mail',
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'أبلغ عن مشكلة إدارية',
                                  style: GoogleFonts.cairo(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.blue,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'لاحظت مشكلة في إجراء ما؟ ساعدنا في تحسين الخدمة.',
                                  style: GoogleFonts.cairo(
                                    fontSize: 11,
                                    color: AppColors.textSub,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: List.generate(_menuItems.length, (i) {
                        final item = _menuItems[i];
                        return Column(
                          children: [
                            InkWell(
                              onTap: () => widget.onNav(item.nav),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color:
                                            item.color.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      alignment: Alignment.center,
                                      child: AppIcon(
                                        item.icon,
                                        size: 18,
                                        color: item.color,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                            item.sub,
                                            style: GoogleFonts.cairo(
                                              fontSize: 11,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                        ],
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
                            if (i < _menuItems.length - 1)
                              Divider(
                                height: 1,
                                color: AppColors.border,
                                indent: 64,
                              ),
                          ],
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_confirmLogout)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.danger.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'هل تريد تسجيل الخروج؟',
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ستحتاج إلى إدخال بياناتك مرة أخرى.',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: widget.onLogout,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.danger,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: Text(
                                    'تأكيد الخروج',
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () =>
                                      setState(() => _confirmLogout = false),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.textSub,
                                    side: BorderSide(color: AppColors.border),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: Text(
                                    'إلغاء',
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => setState(() => _confirmLogout = true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.isDarkMode
                              ? AppColors.softDanger
                              : AppColors.dangerLight,
                          foregroundColor: AppColors.danger,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: AppColors.danger.withValues(alpha: 0.3),
                            ),
                          ),
                        ),
                        child: Text(
                          'تسجيل الخروج',
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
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
