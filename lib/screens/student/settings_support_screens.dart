import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/student_request.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icon.dart';
import '../../widgets/common.dart';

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
                onBack: onBack),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  Text('الحساب والتطبيق',
                      style: GoogleFonts.cairo(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textSub)),
                  Container(
                    decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border)),
                    child: Column(
                      children: [
                        RowItem(
                          icon: 'user',
                          color: AppColors.blue,
                          bg: AppColors.blueLight,
                          title: 'بيانات الحساب',
                          sub: 'البريد الجامعي ورقم الهاتف',
                          onTap: () => onNavigate('account-data'),
                        ),
                        RowItem(
                          icon: 'lock',
                          color: AppColors.purple,
                          bg: AppColors.purpleLight,
                          title: 'تغيير كلمة المرور',
                          sub: 'تحديث كلمة مرور حسابك',
                          onTap: () => onNavigate('change-password'),
                        ),
                        RowItem(
                          icon: 'info',
                          color: AppColors.success,
                          bg: AppColors.successLight,
                          title: 'عن UNIWAY',
                          sub: 'الإصدار 2.4.1 · سياسة الخصوصية',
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

/// بيانات التواصل الجامعية القابلة للتعديل.
class AccountDataScreen extends StatefulWidget {
  final VoidCallback onBack;
  final String email;
  final String phone;
  final void Function(String email, String phone) onSave;

  const AccountDataScreen({
    super.key,
    required this.onBack,
    required this.email,
    required this.phone,
    required this.onSave,
  });

  @override
  State<AccountDataScreen> createState() => _AccountDataScreenState();
}

class _AccountDataScreenState extends State<AccountDataScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.email);
    _phoneController = TextEditingController(text: widget.phone);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSave(_emailController.text.trim(), _phoneController.text.trim());
    setState(() => _saved = true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'بيانات الحساب',
              sub: 'حدّث وسائل التواصل الخاصة بك',
              onBack: widget.onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _SettingsInfoBanner(
                    icon: 'user',
                    color: AppColors.blue,
                    bg: AppColors.blueLight,
                    text:
                        'تأكد من صحة بيانات التواصل لتصلك تحديثات طلباتك وتنبيهات الجامعة.',
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Form(
                      key: _formKey,
                      onChanged: () {
                        if (_saved) setState(() => _saved = false);
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'البريد الجامعي',
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSub,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.right,
                            style: GoogleFonts.cairo(fontSize: 13),
                            decoration: _settingsInputDecoration(
                              hint: 'name@university.edu',
                              icon: 'mail',
                            ),
                            validator: (value) {
                              final email = value?.trim() ?? '';
                              if (email.isEmpty) return 'أدخل البريد الجامعي';
                              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(email)) {
                                return 'أدخل بريدًا إلكترونيًا صحيحًا';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'رقم الهاتف',
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSub,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.right,
                            style: GoogleFonts.cairo(fontSize: 13),
                            decoration: _settingsInputDecoration(
                              hint: '05xxxxxxxx',
                              icon: 'phone',
                            ),
                            validator: (value) {
                              final phone = value?.trim() ?? '';
                              final digits = phone.replaceAll(
                                RegExp(r'[\s()+-]'),
                                '',
                              );
                              if (phone.isEmpty) return 'أدخل رقم الهاتف';
                              if (!RegExp(r'^\d{9,15}$').hasMatch(digits)) {
                                return 'أدخل رقم هاتف صحيحًا';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          PrimaryButton(
                            label: 'حفظ التغييرات',
                            icon: 'check',
                            onPressed: _save,
                          ),
                          if (_saved) ...[
                            const SizedBox(height: 12),
                            const _SettingsSuccessMessage(
                              text:
                                  'تم تحديث بيانات التواصل في الجلسة الحالية.',
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SettingsInfoBanner(
                    icon: 'idCard',
                    color: AppColors.textSub,
                    bg: AppColors.blueLight,
                    text:
                        'رقم الطالب والبيانات الأكاديمية تُدار من نظام الجامعة ولا يمكن تعديلها من هنا.',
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

/// نموذج تغيير كلمة المرور مع تحقق محلي من المدخلات.
class ChangePasswordScreen extends StatefulWidget {
  final VoidCallback onBack;

  const ChangePasswordScreen({super.key, required this.onBack});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _showSuccess = false;
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _showSuccess = true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'تغيير كلمة المرور',
              sub: 'استخدم كلمة مرور قوية وفريدة',
              onBack: widget.onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const _SettingsInfoBanner(
                    icon: 'shield',
                    color: AppColors.purple,
                    bg: AppColors.purpleLight,
                    text:
                        'اختر كلمة مرور لا تقل عن 8 أحرف، واجمع بين الحروف والأرقام.',
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Form(
                      key: _formKey,
                      onChanged: () {
                        if (_showSuccess) {
                          setState(() => _showSuccess = false);
                        }
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _PasswordField(
                            controller: _currentController,
                            label: 'كلمة المرور الحالية',
                            obscureText: _obscureCurrent,
                            onToggleVisibility: () => setState(
                              () => _obscureCurrent = !_obscureCurrent,
                            ),
                            validator: (value) => (value ?? '').isEmpty
                                ? 'أدخل كلمة المرور الحالية'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          _PasswordField(
                            controller: _newController,
                            label: 'كلمة المرور الجديدة',
                            obscureText: _obscureNew,
                            onToggleVisibility: () =>
                                setState(() => _obscureNew = !_obscureNew),
                            validator: (value) {
                              final password = value ?? '';
                              if (password.length < 8) {
                                return 'يجب أن تتكون من 8 أحرف على الأقل';
                              }
                              if (password == _currentController.text) {
                                return 'اختر كلمة مرور مختلفة عن الحالية';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          _PasswordField(
                            controller: _confirmController,
                            label: 'تأكيد كلمة المرور الجديدة',
                            obscureText: _obscureConfirm,
                            onToggleVisibility: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                            validator: (value) => value != _newController.text
                                ? 'كلمتا المرور غير متطابقتين'
                                : null,
                          ),
                          const SizedBox(height: 18),
                          PrimaryButton(
                            label: 'تأكيد التغيير',
                            icon: 'lock',
                            onPressed: _submit,
                          ),
                          if (_showSuccess) ...[
                            const SizedBox(height: 12),
                            const _SettingsInfoBanner(
                              icon: 'info',
                              color: AppColors.warning,
                              bg: AppColors.warningLight,
                              text:
                                  'البيانات مكتملة. يلزم ربط التطبيق بخدمة الجامعة لتحديث كلمة المرور فعليًا.',
                            ),
                          ],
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

/// معلومات التطبيق وروابط صفحات التعريف والخصوصية.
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
              title: 'عن UNIWAY',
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
                            color: AppColors.blueLight,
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
                          'UNIWAY',
                          style: GoogleFonts.cairo(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColors.blue,
                          ),
                        ),
                        Text(
                          'دليل الخدمات الجامعية الذكي',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: AppColors.textSub,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const AppChip(
                          label: 'الإصدار 2.4.1',
                          color: AppColors.blue,
                          bg: AppColors.blueLight,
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
                    child: Column(
                      children: [
                        RowItem(
                          icon: 'shield',
                          color: AppColors.success,
                          bg: AppColors.successLight,
                          title: 'سياسة الخصوصية',
                          sub: 'كيف نتعامل مع بياناتك',
                          onTap: onPrivacy,
                          divider: false,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _SettingsInfoBanner(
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
                  const _SettingsInfoBanner(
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

class _PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool obscureText;
  final VoidCallback onToggleVisibility;
  final String? Function(String?) validator;

  const _PasswordField({
    required this.controller,
    required this.label,
    required this.obscureText,
    required this.onToggleVisibility,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textSub,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          textAlign: TextAlign.right,
          style: GoogleFonts.cairo(fontSize: 13),
          decoration: _settingsInputDecoration(
            hint: '••••••••',
            icon: 'lock',
          ).copyWith(
            suffixIcon: IconButton(
              onPressed: onToggleVisibility,
              icon: AppIcon(
                obscureText ? 'eye' : 'eyeOff',
                size: 18,
                color: AppColors.textMuted,
              ),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }
}

class _SettingsInfoBanner extends StatelessWidget {
  final String icon;
  final Color color;
  final Color bg;
  final String text;

  const _SettingsInfoBanner({
    required this.icon,
    required this.color,
    required this.bg,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          AppIcon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.cairo(
                fontSize: 11,
                height: 1.7,
                color: AppColors.textSub,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSuccessMessage extends StatelessWidget {
  final String text;

  const _SettingsSuccessMessage({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.successLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const AppIcon('checkCircle', size: 18, color: AppColors.success),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.cairo(
                fontSize: 11,
                color: AppColors.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration _settingsInputDecoration({
  required String hint,
  required String icon,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.cairo(
      fontSize: 11,
      color: AppColors.textMuted,
    ),
    prefixIcon: Padding(
      padding: const EdgeInsets.all(12),
      child: AppIcon(icon, size: 18, color: AppColors.textMuted),
    ),
    filled: true,
    fillColor: AppColors.bg,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.blue, width: 1.4),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.danger),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.danger, width: 1.4),
    ),
  );
}

/// سجل طلبات الطالب السابقة لشؤون الطلاب مع مؤشر تقدّم بصري.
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
                onBack: onBack),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: submissions.isEmpty
                    ? [
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'لا توجد طلبات سابقة.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.cairo(
                                fontSize: 13, color: AppColors.textMuted),
                          ),
                        ),
                      ]
                    : submissions.map((submission) {
                        final isComplete = submission.status == 'مكتمل';
                        final color =
                            isComplete ? AppColors.success : AppColors.warning;
                        final bg = isComplete
                            ? AppColors.successLight
                            : AppColors.warningLight;
                        return InkWell(
                          onTap: () => onSelect(submission),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                                color: AppColors.card,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.border)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(submission.request.titleAr,
                                                style: GoogleFonts.cairo(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w800,
                                                    color: AppColors.text)),
                                            Text(
                                                '${submission.id} · ${submission.submittedAt}',
                                                style: GoogleFonts.cairo(
                                                    fontSize: 11,
                                                    color:
                                                        AppColors.textMuted)),
                                          ],
                                        ),
                                      ),
                                      Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                              color: bg,
                                              borderRadius:
                                                  BorderRadius.circular(20)),
                                          child: Text(submission.status,
                                              style: GoogleFonts.cairo(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  color: color))),
                                      const SizedBox(width: 6),
                                      AppIcon('chevronLeft',
                                          size: 14, color: AppColors.textMuted),
                                    ]),
                                const SizedBox(height: 10),
                                Row(
                                  children: List.generate(4, (i) {
                                    return Expanded(
                                      child: Container(
                                        height: 4,
                                        margin: EdgeInsets.only(
                                            left: i < 3 ? 4 : 0),
                                        decoration: BoxDecoration(
                                            color: i < submission.progressSteps
                                                ? color
                                                : AppColors.border,
                                            borderRadius:
                                                BorderRadius.circular(4)),
                                      ),
                                    );
                                  }),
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

  static const _supportEmail = 'uniway.eg@gmail.com';
  static const _supportPhone = '15264';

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
                      color: AppColors.blueLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.blue.withValues(alpha: 0.2)),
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
                    value: _supportEmail,
                    actionLabel: 'إرسال بريد إلكتروني',
                    onTap: () => _openContact(
                      context,
                      Uri(
                        scheme: 'mailto',
                        path: _supportEmail,
                        queryParameters: {
                          'subject': 'التواصل مع دعم UNIWAY',
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SupportContactCard(
                    icon: Icons.call_outlined,
                    title: 'رقم الهاتف',
                    value: _supportPhone,
                    actionLabel: 'اتصال',
                    onTap: () => _openContact(
                      context,
                      Uri(scheme: 'tel', path: _supportPhone),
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
                  color: AppColors.blueLight,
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
                            const AppIcon('checkCircle',
                                size: 52, color: AppColors.success),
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
                                    fontSize: 13, color: AppColors.text),
                                decoration: InputDecoration(
                                  labelText: 'تعليق (اختياري)',
                                  hintText: 'اكتب ملاحظتك عن التطبيق',
                                  labelStyle: GoogleFonts.cairo(
                                      fontSize: 12, color: AppColors.textSub),
                                  hintStyle: GoogleFonts.cairo(
                                      fontSize: 11, color: AppColors.textMuted),
                                  filled: true,
                                  fillColor: AppColors.bg,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                        color: AppColors.border),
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
