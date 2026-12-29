import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/app_constants.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_icon.dart';
import '../../../widgets/common.dart';
import 'settings_widgets.dart';

/// خيارات تحديث بيانات الحساب ومعلومات التطبيق.
class StudentSettingsScreen extends StatelessWidget {
  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  const StudentSettingsScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'تحديث بيانات',
              sub: 'إدارة بيانات الحساب ومعلومات التطبيق',
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'الحساب والتطبيق',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSub,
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
                      children: [
                        RowItem(
                          icon: 'user',
                          color: AppColors.blue,
                          bg: AppColors.softBlue,
                          title: 'بيانات الحساب',
                          sub: 'البريد الجامعي ورقم الهاتف',
                          onTap: () => onNavigate('account-data'),
                        ),
                        RowItem(
                          icon: 'lock',
                          color: AppColors.purple,
                          bg: AppColors.softPurple,
                          title: 'تغيير كلمة المرور',
                          sub: 'تحديث كلمة مرور حسابك',
                          onTap: () => onNavigate('change-password'),
                        ),
                        RowItem(
                          icon: 'info',
                          color: AppColors.success,
                          bg: AppColors.softSuccess,
                          title: 'عن ${AppConstants.appName}',
                          sub:
                              'الإصدار ${AppConstants.appVersion} · سياسة الخصوصية',
                          divider: false,
                          onTap: () => onNavigate('about-app'),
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

/// إعدادات إشعارات التطبيق ومظهره.
class AppSettingsScreen extends StatefulWidget {
  final VoidCallback onBack;
  final bool notificationsEnabled;
  final bool darkModeEnabled;
  final Future<void> Function(bool enabled) onNotificationsChanged;
  final Future<void> Function(bool enabled) onDarkModeChanged;

  const AppSettingsScreen({
    super.key,
    required this.onBack,
    required this.notificationsEnabled,
    required this.darkModeEnabled,
    required this.onNotificationsChanged,
    required this.onDarkModeChanged,
  });

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  Future<void> _updateSetting(Future<void> Function() update) async {
    try {
      await update();
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر حفظ الإعدادات: $error')),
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
              title: 'الإعدادات',
              sub: 'إعدادات إشعارات التطبيق ومظهره',
              onBack: widget.onBack,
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
                      children: [
                        SwitchListTile.adaptive(
                          secondary: const Icon(Icons.notifications_outlined),
                          title: Text(
                            'إشعارات التطبيق',
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                          subtitle: Text(
                            'إظهار أو إخفاء مؤشرات الإشعارات داخل التطبيق',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                          value: widget.notificationsEnabled,
                          activeTrackColor: AppColors.blue,
                          onChanged: (enabled) => _updateSetting(
                            () => widget.onNotificationsChanged(enabled),
                          ),
                        ),
                        Divider(height: 1, color: AppColors.border),
                        SwitchListTile.adaptive(
                          secondary: const Icon(Icons.dark_mode_outlined),
                          title: Text(
                            'الوضع الداكن',
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                          subtitle: Text(
                            'تبديل المظهر مع الحفاظ على ألوان UNIWAY',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                          value: widget.darkModeEnabled,
                          activeTrackColor: AppColors.blue,
                          onChanged: (enabled) => _updateSetting(
                            () => widget.onDarkModeChanged(enabled),
                          ),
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

/// معلومات التطبيق وروابط التعريف والخصوصية.
class AboutAppScreen extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onPrivacy;
  final VoidCallback onSupport;

  const AboutAppScreen({
    super.key,
    required this.onBack,
    required this.onPrivacy,
    required this.onSupport,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'عن ${AppConstants.appName}',
              sub: 'دليلك للخدمات الجامعية',
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: AppColors.softBlue,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          alignment: Alignment.center,
                          child: const AppIcon(
                            'grad',
                            size: 34,
                            color: AppColors.blue,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppConstants.appName,
                          style: GoogleFonts.cairo(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColors.blue,
                          ),
                        ),
                        Text(
                          AppConstants.appSubtitle,
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: AppColors.textSub,
                          ),
                        ),
                        const SizedBox(height: 12),
                        AppChip(
                          label: 'الإصدار ${AppConstants.appVersion}',
                          color: AppColors.blue,
                          bg: AppColors.softBlue,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: RowItem(
                      icon: 'shield',
                      color: AppColors.success,
                      bg: AppColors.softSuccess,
                      title: 'سياسة الخصوصية',
                      sub: 'كيف نتعامل مع بياناتك',
                      onTap: onPrivacy,
                      divider: false,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const SettingsInfoBanner(
                    icon: 'info',
                    color: AppColors.blue,
                    bg: AppColors.blueLight,
                    text:
                        'UNIWAY يساعدك على الوصول إلى الخدمات الأكاديمية ومتابعة طلباتك الجامعية من مكان واحد.',
                  ),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    label: 'تواصل مع الدعم',
                    onPressed: onSupport,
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

/// شرح موجز وواضح للبيانات التي يتعامل معها التطبيق.
class PrivacyPolicyScreen extends StatelessWidget {
  final VoidCallback onBack;

  const PrivacyPolicyScreen({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    const sections = [
      (
        'البيانات التي نستخدمها',
        'قد يعرض التطبيق بيانات الحساب ووسائل التواصل والطلبات الأكاديمية التي تدخلها أثناء استخدام الخدمات.'
      ),
      (
        'استخدام البيانات',
        'تُستخدم البيانات لتخصيص تجربتك، وعرض الخدمات المناسبة، ومساعدتك على متابعة الطلبات والتنبيهات.'
      ),
      (
        'حماية البيانات',
        'حافظ على سرية كلمة المرور ولا تشاركها مع الآخرين. لا تُدخل معلومات حساسة إلا عبر القنوات الجامعية المعتمدة.'
      ),
      (
        'التحكم ببياناتك',
        'يمكنك تعديل بيانات التواصل من صفحة بيانات الحساب. أما البيانات الأكاديمية فتُحدّث من أنظمة الجامعة.'
      ),
    ];

    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'سياسة الخصوصية',
              sub: 'آخر تحديث: أكتوبر 2026',
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const SettingsInfoBanner(
                    icon: 'shield',
                    color: AppColors.success,
                    bg: AppColors.successLight,
                    text:
                        'هذا ملخص توضيحي للنسخة الحالية. تُحدد سياسة الجامعة الرسمية تفاصيل معالجة بيانات الحساب والخدمات.',
                  ),
                  const SizedBox(height: 12),
                  ...sections.map(
                    (section) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            section.$1,
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            section.$2,
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              height: 1.8,
                              color: AppColors.textSub,
                            ),
                          ),
                        ],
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
