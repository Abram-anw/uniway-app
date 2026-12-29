import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_constants.dart';
import '../../repositories/auth_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icon.dart';

class _DemoAccount {
  final String label, id, hint;
  const _DemoAccount(this.label, this.id, this.hint);
}

const _demoAccounts = [
  _DemoAccount('طالب', '20210145', 'الصفحة الرئيسية للطالب'),
];

/// شاشة تسجيل الدخول للطلاب فقط (تصميم زجاجي ليلي مستقبلي مع الإبقاء التام على نفس المنطق والوظائف).
class LoginScreen extends StatefulWidget {
  final VoidCallback onLogin;
  final VoidCallback onHighSchool;
  final AuthRepository authRepository;
  final String? initialStudentId;
  final Future<void> Function(String? studentId)? onRememberStudentId;

  const LoginScreen({
    super.key,
    required this.onLogin,
    required this.onHighSchool,
    this.authRepository = const MockAuthRepository(),
    this.initialStudentId,
    this.onRememberStudentId,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // ألوان التصميم الزجاجي المستوحاة من الصورة المرجعية
  static const Color _navyDeep = Color(0xFF071124);
  static const Color _glassTop = Color(0xFF233554);
  static const Color _glassBottom = Color(0xFF0E1B31);
  static const Color _inputFill = Color(0xFF334766);
  static const Color _glowGold = Color(0xFFF6C46D);
  static const Color _glowCyan = Color(0xFF56C2FF);
  static const Color _btnBlue = Color(0xFF2F6BFF);
  static const Color _btnIndigo = Color(0xFF4F55F1);
  static const Color _btnPurple = Color(0xFF7B4EF2);
  static const Color _textLight = Color(0xFFF8FAFC);
  static const Color _textSoft = Color(0xFFC2D0E4);
  static const Color _textMutedDark = Color(0xFF91A6C2);

  late final TextEditingController _idCtrl;
  final _passCtrl = TextEditingController();
  final _idFocus = FocusNode();
  final _passFocus = FocusNode();
  bool _showPass = false;
  late bool _remember;
  bool _showDemo = false;
  bool _loading = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _idCtrl = TextEditingController(text: widget.initialStudentId ?? '');
    _remember = true;
    _idFocus.addListener(_onFocusChange);
    _passFocus.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _idFocus.removeListener(_onFocusChange);
    _passFocus.removeListener(_onFocusChange);
    _idFocus.dispose();
    _passFocus.dispose();
    _idCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() {
      _error = '';
      _loading = true;
    });
    final result = await widget.authRepository.login(
      universityId: _idCtrl.text,
      password: _passCtrl.text,
    );
    if (!mounted) return;
    if (result.isFailure) {
      setState(() {
        _loading = false;
        _error = result.error!.message;
      });
      return;
    }
    await widget.onRememberStudentId?.call(_remember ? result.data : null);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    setState(() => _loading = false);
    widget.onLogin();
  }

  void _showForgotPasswordDialog() {
    final resetIdCtrl = TextEditingController(text: _idCtrl.text.trim());
    String message = '';
    bool isSuccess = false;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF13223A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.18),
            ),
          ),
          title: Text(
            'استعادة كلمة المرور',
            style: GoogleFonts.cairo(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _textLight,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'أدخل الكود الجامعي أو تواصل مع دعم ${AppConstants.appName} على ${AppConstants.supportPhone}.',
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  color: _textSoft,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: resetIdCtrl,
                textAlign: TextAlign.right,
                style: GoogleFonts.cairo(fontSize: 13, color: _textLight),
                decoration: InputDecoration(
                  hintText: 'مثال: 20210145',
                  hintStyle: GoogleFonts.cairo(
                    fontSize: 12,
                    color: _textMutedDark,
                  ),
                  filled: true,
                  fillColor: _inputFill.withValues(alpha: 0.48),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _glowCyan, width: 1.4),
                  ),
                ),
              ),
              if (message.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  message,
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isSuccess
                        ? const Color(0xFF4ADE80)
                        : const Color(0xFFF87171),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'إغلاق',
                style: GoogleFonts.cairo(color: _textSoft),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_btnBlue, _btnIndigo, _btnPurple],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ElevatedButton(
                onPressed: () async {
                  final res = await widget.authRepository
                      .requestPasswordReset(resetIdCtrl.text);
                  if (!dialogContext.mounted) return;
                  setDialogState(() {
                    if (res.isSuccess) {
                      isSuccess = true;
                      message =
                          'تم تسجيل طلب الاستعادة محليًا. سيتم إرسال رابط عبر البريد الجامعي عند تفعيل خادم الجامعة.';
                    } else {
                      isSuccess = false;
                      message = res.error!.message;
                    }
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text('إرسال الطلب', style: GoogleFonts.cairo()),
              ),
            ),
          ],
        ),
      ),
    ).whenComplete(resetIdCtrl.dispose);
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _navyDeep,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 720;
          return Stack(
            fit: StackFit.expand,
            children: [
              // خلفية الجامعة الليلية المستقبلية
              Positioned.fill(
                child: Image.asset(
                  'assets/images/login_bg.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  errorBuilder: (_, __, ___) => const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(0, -0.2),
                        radius: 1.15,
                        colors: [
                          Color(0xFF1A355B),
                          Color(0xFF0C1A32),
                          _navyDeep,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // طبقة تعتيم وتدرّج لطيف لإبراز البطاقة الزجاجية والنصوص
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.15),
                      radius: 0.95,
                      colors: [
                        const Color(0xFF16325C).withValues(alpha: 0.12),
                        _navyDeep.withValues(alpha: 0.42),
                        _navyDeep.withValues(alpha: 0.68),
                      ],
                    ),
                  ),
                ),
              ),
              // هالات ضوئية خافتة أعلى وأسفل البطاقة المركزية
              Positioned.fill(
                child: IgnorePointer(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.translate(
                        offset: const Offset(0, -180),
                        child: Container(
                          width: 340,
                          height: 220,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                _glowCyan.withValues(alpha: 0.16),
                                _glowGold.withValues(alpha: 0.06),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, 140),
                        child: Container(
                          width: 420,
                          height: 240,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                _btnIndigo.withValues(alpha: 0.22),
                                _btnPurple.withValues(alpha: 0.08),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // شارات الزوايا الزجاجية الزخرفية في الشاشات العريضة (مثل الصورة المرجعية)
              if (isWide) ...[
                const Positioned(
                  top: 22,
                  right: 24,
                  child: _CornerGlassBadge(
                    icon: 'users',
                    label: 'بوابة الطالب والخدمات الجامعية',
                  ),
                ),
                const Positioned(
                  bottom: 20,
                  right: 24,
                  child: _CornerGlassBadge(
                    icon: 'settings',
                    label: 'نظام UNIWAY الذكي',
                  ),
                ),
              ],
              // المحتوى الرئيسي القابل للتمرير مع توسيط البطاقة الزجاجية
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 24 : 18,
                      vertical: 28,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // البطاقة الزجاجية مع الشارة العلوية العائمة UNIWAY
                          Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.topCenter,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 30),
                                child: _buildGlassCard(),
                              ),
                              _buildFloatingBrandPill(),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // لوحة البيانات التجريبية الزجاجية أسفل البطاقة
                          _buildDemoPanel(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFloatingBrandPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF334966),
            Color(0xFF172742),
            Color(0xFF102036),
          ],
        ),
        border: Border.all(
          color: _glowGold.withValues(alpha: 0.65),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: _glowGold.withValues(alpha: 0.32),
            blurRadius: 20,
            spreadRadius: 0.5,
            offset: const Offset(0, -2),
          ),
          BoxShadow(
            color: _glowCyan.withValues(alpha: 0.28),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [Color(0xFF1E3A63), Color(0xFF0A1629)],
              ),
              border: Border.all(
                color: _glowGold.withValues(alpha: 0.85),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _glowGold.withValues(alpha: 0.35),
                  blurRadius: 10,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: const AppIcon('grad', size: 20, color: _textLight),
          ),
          const SizedBox(width: 12),
          Text(
            AppConstants.appName,
            style: GoogleFonts.cairo(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: _textLight,
              letterSpacing: 1.6,
              height: 1.1,
              shadows: [
                Shadow(
                  color: _glowCyan.withValues(alpha: 0.4),
                  blurRadius: 12,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCard() {
    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.48),
              blurRadius: 42,
              spreadRadius: 2,
              offset: const Offset(0, 22),
            ),
            BoxShadow(
              color: _glowCyan.withValues(alpha: 0.14),
              blurRadius: 28,
              spreadRadius: -4,
              offset: const Offset(0, -4),
            ),
            BoxShadow(
              color: _btnPurple.withValues(alpha: 0.16),
              blurRadius: 34,
              spreadRadius: -6,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _glassTop.withValues(alpha: 0.56),
                    const Color(0xFF14233C).withValues(alpha: 0.66),
                    _glassBottom.withValues(alpha: 0.78),
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.24),
                  width: 1.15,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'جامعتك... في طريق واحد',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFEDE6D6),
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'تسجيل الدخول',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: _textLight,
                      height: 1.25,
                      shadows: [
                        Shadow(
                          color: _glowCyan.withValues(alpha: 0.28),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'أدخل بياناتك وسيتم توجيهك تلقائيًا حسب صلاحية حسابك',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: _textSoft.withValues(alpha: 0.88),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildField(
                    label: 'الكود الجامعي',
                    icon: 'idCard',
                    controller: _idCtrl,
                    focusNode: _idFocus,
                    hint: 'مثال: 20210145',
                  ),
                  const SizedBox(height: 14),
                  _buildPassField(),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () => setState(() => _remember = !_remember),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                width: 19,
                                height: 19,
                                decoration: BoxDecoration(
                                  gradient: _remember
                                      ? const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [_btnBlue, _btnIndigo],
                                        )
                                      : null,
                                  color: _remember
                                      ? null
                                      : _inputFill.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: _remember
                                        ? const Color(0xFF819BFF)
                                        : Colors.white.withValues(alpha: 0.35),
                                    width: 1.5,
                                  ),
                                  boxShadow: _remember
                                      ? [
                                          BoxShadow(
                                            color:
                                                _btnBlue.withValues(alpha: 0.5),
                                            blurRadius: 10,
                                          ),
                                        ]
                                      : null,
                                ),
                                alignment: Alignment.center,
                                child: _remember
                                    ? const AppIcon(
                                        'check',
                                        size: 11,
                                        strokeWidth: 3,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'تذكرني',
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _textLight.withValues(alpha: 0.92),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: _showForgotPasswordDialog,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Text(
                            'نسيت كلمة المرور؟',
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _textSoft.withValues(alpha: 0.92),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_error.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4C1520).withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.danger.withValues(alpha: 0.65),
                        ),
                      ),
                      child: Row(
                        children: [
                          const AppIcon(
                            'alert',
                            size: 15,
                            strokeWidth: 2,
                            color: Color(0xFFFCA5A5),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _error,
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFFECACA),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _buildPrimaryLoginButton(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'أو',
                          style: GoogleFonts.cairo(
                            fontSize: 11.5,
                            color: _textMutedDark,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: widget.onHighSchool,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _textLight,
                        backgroundColor: Colors.white.withValues(alpha: 0.06),
                        side: BorderSide(
                          color: _glowCyan.withValues(alpha: 0.45),
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: Text(
                        'أنا طالب قادم من الثانوية',
                        style: GoogleFonts.cairo(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'الحسابات يتم إنشاؤها بواسطة إدارة الجامعة',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      fontSize: 10.5,
                      color: _textMutedDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrimaryLoginButton() {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        gradient: _loading
            ? LinearGradient(
                colors: [
                  _inputFill.withValues(alpha: 0.7),
                  _inputFill.withValues(alpha: 0.55),
                ],
              )
            : const LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [_btnBlue, _btnIndigo, _btnPurple],
              ),
        border: Border.all(
          color: _loading
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.25),
        ),
        boxShadow: _loading
            ? null
            : [
                BoxShadow(
                  color: _btnBlue.withValues(alpha: 0.42),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: _btnPurple.withValues(alpha: 0.35),
                  blurRadius: 22,
                  offset: const Offset(-6, 6),
                ),
              ],
      ),
      child: ElevatedButton(
        onPressed: _loading ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          disabledForegroundColor: _textSoft,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!_loading) ...[
              const Icon(Icons.arrow_forward_rounded, size: 18),
              const SizedBox(width: 8),
            ],
            Text(
              _loading ? 'جارٍ تسجيل الدخول...' : 'تسجيل الدخول',
              style: GoogleFonts.cairo(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required String icon,
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hint,
  }) {
    final focused = focusNode.hasFocus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: _textLight.withValues(alpha: 0.94),
          ),
        ),
        const SizedBox(height: 7),
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: _inputFill.withValues(alpha: focused ? 0.56 : 0.44),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: focused
                  ? _glowCyan.withValues(alpha: 0.92)
                  : Colors.white.withValues(alpha: 0.22),
              width: focused ? 1.5 : 1.1,
            ),
            boxShadow: focused
                ? [
                    BoxShadow(
                      color: _glowCyan.withValues(alpha: 0.28),
                      blurRadius: 14,
                    ),
                    BoxShadow(
                      color: _btnBlue.withValues(alpha: 0.22),
                      blurRadius: 18,
                    ),
                  ]
                : null,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              AppIcon(
                icon,
                size: 17,
                strokeWidth: 1.8,
                color: focused ? _glowCyan : _textSoft.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  onChanged: (_) => setState(() => _error = ''),
                  textAlign: TextAlign.right,
                  cursorColor: _glowCyan,
                  style: GoogleFonts.cairo(
                    fontSize: 13.5,
                    color: _textLight,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: GoogleFonts.cairo(
                      fontSize: 12.5,
                      color: _textSoft.withValues(alpha: 0.62),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPassField() {
    final focused = _passFocus.hasFocus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'كلمة المرور',
          style: GoogleFonts.cairo(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: _textLight.withValues(alpha: 0.94),
          ),
        ),
        const SizedBox(height: 7),
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: _inputFill.withValues(alpha: focused ? 0.56 : 0.44),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: focused
                  ? _glowCyan.withValues(alpha: 0.92)
                  : Colors.white.withValues(alpha: 0.22),
              width: focused ? 1.5 : 1.1,
            ),
            boxShadow: focused
                ? [
                    BoxShadow(
                      color: _glowCyan.withValues(alpha: 0.28),
                      blurRadius: 14,
                    ),
                    BoxShadow(
                      color: _btnBlue.withValues(alpha: 0.22),
                      blurRadius: 18,
                    ),
                  ]
                : null,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              AppIcon(
                'lock',
                size: 17,
                strokeWidth: 1.8,
                color: focused ? _glowCyan : _textSoft.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _passCtrl,
                  focusNode: _passFocus,
                  obscureText: !_showPass,
                  onSubmitted: (_) {
                    if (!_loading) _handleLogin();
                  },
                  onChanged: (_) => setState(() => _error = ''),
                  textAlign: TextAlign.right,
                  cursorColor: _glowCyan,
                  style: GoogleFonts.cairo(
                    fontSize: 13.5,
                    color: _textLight,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    hintStyle: GoogleFonts.cairo(
                      fontSize: 12.5,
                      color: _textSoft.withValues(alpha: 0.62),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
              InkWell(
                onTap: () => setState(() => _showPass = !_showPass),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: AppIcon(
                    _showPass ? 'eyeOff' : 'eye',
                    size: 17,
                    strokeWidth: 1.8,
                    color: _textSoft.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDemoPanel() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _glassTop.withValues(alpha: 0.50),
                _glassBottom.withValues(alpha: 0.68),
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: () => setState(() => _showDemo = !_showDemo),
                borderRadius: BorderRadius.circular(18),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _glowGold,
                              boxShadow: [
                                BoxShadow(
                                  color: _glowGold.withValues(alpha: 0.7),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 9),
                          Text(
                            'بيانات تجريبية للدخول',
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: _textLight,
                            ),
                          ),
                        ],
                      ),
                      AppIcon(
                        _showDemo ? 'chevronRight' : 'chevronLeft',
                        size: 14,
                        strokeWidth: 2,
                        color: _glowCyan,
                      ),
                    ],
                  ),
                ),
              ),
              if (_showDemo)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: Column(
                    children: [
                      ..._demoAccounts.map(
                        (demo) => InkWell(
                          onTap: () {
                            setState(() {
                              _idCtrl.text = demo.id;
                              _passCtrl.text = '123456';
                              _error = '';
                            });
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _glowCyan.withValues(alpha: 0.28),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: _btnBlue.withValues(alpha: 0.22),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: _glowCyan.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: const AppIcon(
                                    'user',
                                    size: 16,
                                    color: _glowCyan,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${demo.label}: ${demo.id}',
                                        style: GoogleFonts.cairo(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: _textLight,
                                        ),
                                      ),
                                      Text(
                                        demo.hint,
                                        style: GoogleFonts.cairo(
                                          fontSize: 10,
                                          color: _textSoft.withValues(
                                            alpha: 0.78,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.24),
                                    ),
                                  ),
                                  child: Text(
                                    'استخدام',
                                    style: GoogleFonts.cairo(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: _textLight,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'كلمة المرور لجميع الحسابات: 123456',
                        style: GoogleFonts.cairo(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: _glowGold.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CornerGlassBadge extends StatelessWidget {
  final String icon;
  final String label;

  const _CornerGlassBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF172742).withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(
                icon,
                size: 15,
                color: Colors.white.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.cairo(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
