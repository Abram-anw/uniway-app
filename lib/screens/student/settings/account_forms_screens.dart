import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/common.dart';
import 'settings_widgets.dart';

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
                  const SettingsInfoBanner(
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
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              color: AppColors.text,
                            ),
                            decoration: settingsInputDecoration(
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
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              color: AppColors.text,
                            ),
                            decoration: settingsInputDecoration(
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
                            const SettingsSuccessMessage(
                              text:
                                  'تم تحديث بيانات التواصل في الجلسة الحالية.',
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SettingsInfoBanner(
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
                  const SettingsInfoBanner(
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
                          PasswordField(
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
                          PasswordField(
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
                          PasswordField(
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
                            const SettingsInfoBanner(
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
