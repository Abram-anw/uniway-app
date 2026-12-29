import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/validators.dart';
import '../../../data/mock_seed_data.dart';
import '../../../models/graduation_request.dart';
import '../../../models/student_profile.dart';
import '../../../services/file_upload_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_icon.dart';
import '../../../widgets/common.dart';
import 'request_form_widgets.dart';

/// نموذج طلب استخراج شهادة التخرج المخصّص — مستقل تمامًا عن نموذج شئون الطلاب العام.
class GraduationScreen extends StatefulWidget {
  final VoidCallback onBack;
  final bool creditHoursEligible;
  final StudentProfile? profile;
  final Future<String> Function(String paymentFileName)? onSubmitRequest;
  final Future<String> Function(GraduationCertificateRequest request)?
      onSubmitGraduationRequest;
  final VoidCallback? onTrack;
  final FileUploadService fileUploadService;

  const GraduationScreen({
    super.key,
    required this.onBack,
    this.creditHoursEligible = true,
    this.profile,
    this.onSubmitRequest,
    this.onSubmitGraduationRequest,
    this.onTrack,
    this.fileUploadService = const FileUploadService(),
  });

  @override
  State<GraduationScreen> createState() => _GraduationScreenState();
}

class _GraduationScreenState extends State<GraduationScreen> {
  // حقول شهادة التخرج الـ 12
  String? _certType = graduationCertificateTypes.first;
  String? _certLang = graduationCertificateLanguages.first;
  final _certCountCtrl = TextEditingController(text: '1');
  late final TextEditingController _nameCtrl;
  late final TextEditingController _specializationCtrl;
  late int _gradYear;
  String? _gradRound = graduationRounds.first;
  late final TextEditingController _mobileCtrl;
  late final TextEditingController _nationalIdCtrl;
  DateTime? _dateOfBirth;
  late final TextEditingController _gpaCtrl;
  late final TextEditingController _overallGradeCtrl;

  // إيصال الدفع والحالة
  int _step = 0;
  String? _paymentFile;
  bool _picking = false;
  bool _confirm = false;
  bool _touched = false;
  String _submittedRequestId = '';

  late final List<int> _yearOptions;

  @override
  void initState() {
    super.initState();
    final p = widget.profile ?? MockSeedData.studentProfile;
    final currentYear = DateTime.now().year;
    _yearOptions = List.generate(12, (i) => currentYear + 2 - i);
    _gradYear = p.expectedGraduationYear != null &&
            _yearOptions.contains(p.expectedGraduationYear)
        ? p.expectedGraduationYear!
        : currentYear;
    _nameCtrl = TextEditingController(text: p.fullName);
    _specializationCtrl = TextEditingController(text: p.department);
    _mobileCtrl = TextEditingController(text: p.phone);
    _nationalIdCtrl = TextEditingController(text: p.nationalId ?? '');
    _dateOfBirth = p.dateOfBirth;
    _gpaCtrl = TextEditingController(text: p.gpa.toStringAsFixed(2));
    _overallGradeCtrl = TextEditingController(text: p.overallGradeLabel);
  }

  @override
  void dispose() {
    _certCountCtrl.dispose();
    _nameCtrl.dispose();
    _specializationCtrl.dispose();
    _mobileCtrl.dispose();
    _nationalIdCtrl.dispose();
    _gpaCtrl.dispose();
    _overallGradeCtrl.dispose();
    super.dispose();
  }

  String? get _countError =>
      AppValidators.validatePositiveInt(_certCountCtrl.text, min: 1);
  String? get _nameError =>
      _nameCtrl.text.trim().isEmpty ? 'أدخل الاسم بالكامل' : null;
  String? get _mobileError =>
      AppValidators.validateEgyptianMobile(_mobileCtrl.text);
  String? get _nationalIdError =>
      AppValidators.validateEgyptianNationalId(_nationalIdCtrl.text);
  String? get _dobError => _dateOfBirth == null ? 'اختر تاريخ الميلاد' : null;

  bool get _formValid =>
      _certType != null &&
      _certLang != null &&
      _gradRound != null &&
      _countError == null &&
      _nameError == null &&
      _mobileError == null &&
      _nationalIdError == null &&
      _dobError == null;

  bool get _ready =>
      widget.creditHoursEligible && _formValid && _paymentFile != null;

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final initial = _dateOfBirth ?? DateTime(now.year - 22, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year - 16, 12, 31),
      helpText: 'اختر تاريخ الميلاد',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
    );
    if (picked != null && mounted) {
      setState(() => _dateOfBirth = picked);
    }
  }

  Future<void> _pickPaymentProof() async {
    setState(() => _picking = true);
    final result = await widget.fileUploadService.pickDocuments(
      maxFiles: 1,
      fallbackPrefix: 'graduation-payment',
    );
    if (!mounted) return;
    setState(() => _picking = false);
    if (result.cancelled) return;
    if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error!)),
      );
      return;
    }
    setState(() => _paymentFile = result.files.first.name);
  }

  Future<void> _confirmSubmit() async {
    final fileName = _paymentFile;
    if (fileName == null) return;
    final gradReq = GraduationCertificateRequest(
      certificateType: _certType!,
      certificateLanguage: _certLang!,
      certificateCount: int.parse(_certCountCtrl.text.trim()),
      fullName: _nameCtrl.text.trim(),
      specialization: _specializationCtrl.text.trim(),
      graduationYear: _gradYear,
      graduationRound: _gradRound!,
      mobileNumber: _mobileCtrl.text.trim(),
      nationalId: _nationalIdCtrl.text.trim(),
      dateOfBirth: AppValidators.formatDate(_dateOfBirth!),
      cumulativeGpa: double.tryParse(_gpaCtrl.text.trim()) ?? 0.0,
      overallGrade: _overallGradeCtrl.text.trim(),
      paymentReceiptFile: fileName,
    );

    String reqId = 'GRAD-${DateTime.now().year}-000001';
    if (widget.onSubmitGraduationRequest != null) {
      reqId = await widget.onSubmitGraduationRequest!(gradReq);
    } else if (widget.onSubmitRequest != null) {
      reqId = await widget.onSubmitRequest!(fileName);
    }
    if (!mounted) return;
    setState(() {
      _confirm = false;
      _submittedRequestId = reqId;
      _step = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final eligible = widget.creditHoursEligible;
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                BackHeader(
                  title: 'طلب شهادة التخرج',
                  sub: 'نموذج مخصّص لاستخراج شهادة التخرج',
                  onBack: widget.onBack,
                ),
                Expanded(
                  child: _step == 0
                      ? ListView(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                          children: [
                            // شريط الأهلية
                            Container(
                              padding: const EdgeInsets.all(14),
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: eligible
                                    ? (AppColors.isDarkMode
                                        ? AppColors.softSuccess
                                        : AppColors.successLight)
                                    : (AppColors.isDarkMode
                                        ? AppColors.softDanger
                                        : AppColors.dangerLight),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: eligible
                                      ? AppColors.success
                                      : AppColors.danger,
                                ),
                              ),
                              child: Row(
                                children: [
                                  AppIcon(
                                    eligible ? 'checkCircle' : 'alert',
                                    size: 20,
                                    color: eligible
                                        ? AppColors.success
                                        : AppColors.danger,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      eligible
                                          ? 'مؤهل لاستخراج شهادة التخرج'
                                          : 'غير مؤهل لاستخراج شهادة التخرج حاليًا — يرجى استكمال جميع متطلبات التخرج أولًا.',
                                      style: GoogleFonts.cairo(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: eligible
                                            ? AppColors.success
                                            : AppColors.danger,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (eligible) ...[
                              _buildCertificateInfoSection(),
                              _buildStudentInfoSection(),
                              _buildPaymentReceiptSection(),
                            ],
                          ],
                        )
                      : _buildSuccessView(),
                ),
                if (_step == 0 && eligible)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: PrimaryButton(
                      label: 'إرسال الطلب',
                      onPressed: _ready
                          ? () => setState(() {
                                _touched = true;
                                _confirm = true;
                              })
                          : null,
                    ),
                  ),
              ],
            ),
            if (_confirm)
              ConfirmDialogOverlay(
                title: 'هل أنت متأكد من إرسال الطلب؟',
                body:
                    'سيتم تسجيل طلب شهادة التخرج بكل البيانات الموضحة وإيصال الدفع في سجل طلباتك.',
                confirmLabel: 'إرسال الطلب',
                onCancel: () => setState(() => _confirm = false),
                onConfirm: _confirmSubmit,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCertificateInfoSection() {
    return RequestFormSectionCard(
      title: 'بيانات شهادة التخرج',
      icon: 'award',
      children: [
        RequestDropdownField<String>(
          label: 'نوع الشهادة',
          value: _certType,
          items: graduationCertificateTypes,
          itemLabel: (s) => s,
          requiredField: true,
          onChanged: (v) => setState(() => _certType = v),
        ),
        RequestDropdownField<String>(
          label: 'لغة الشهادة',
          value: _certLang,
          items: graduationCertificateLanguages,
          itemLabel: (s) => s,
          requiredField: true,
          onChanged: (v) => setState(() => _certLang = v),
        ),
        RequestTextField(
          label: 'عدد الشهادات',
          controller: _certCountCtrl,
          requiredField: true,
          hint: '1',
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          errorText: (_touched || _certCountCtrl.text.isNotEmpty)
              ? _countError
              : null,
          onChanged: (_) => setState(() => _touched = true),
        ),
      ],
    );
  }

  Widget _buildStudentInfoSection() {
    return RequestFormSectionCard(
      title: 'بيانات الطالب الأكاديمية والشخصية',
      icon: 'grad',
      children: [
        RequestTextField(
          label: 'الاسم',
          controller: _nameCtrl,
          requiredField: true,
          hint: 'الاسم الكامل كما يظهر في الشهادة',
          errorText: _touched ? _nameError : null,
          onChanged: (_) => setState(() => _touched = true),
        ),
        RequestTextField(
          label: 'التخصص',
          controller: _specializationCtrl,
          readOnly: true,
          requiredField: true,
        ),
        RequestDropdownField<int>(
          label: 'سنة التخرج',
          value: _gradYear,
          items: _yearOptions,
          itemLabel: (y) => '$y',
          requiredField: true,
          onChanged: (v) {
            if (v != null) setState(() => _gradYear = v);
          },
        ),
        RequestDropdownField<String>(
          label: 'الدور',
          value: _gradRound,
          items: graduationRounds,
          itemLabel: (s) => s,
          requiredField: true,
          onChanged: (v) => setState(() => _gradRound = v),
        ),
        RequestTextField(
          label: 'رقم الموبايل',
          controller: _mobileCtrl,
          requiredField: true,
          hint: '01012345678',
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          errorText:
              (_touched || _mobileCtrl.text.isNotEmpty) ? _mobileError : null,
          onChanged: (_) => setState(() => _touched = true),
        ),
        RequestTextField(
          label: 'الرقم القومي',
          controller: _nationalIdCtrl,
          requiredField: true,
          hint: '14 رقمًا مصريًا',
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(14),
          ],
          errorText: (_touched || _nationalIdCtrl.text.isNotEmpty)
              ? _nationalIdError
              : null,
          onChanged: (val) {
            final extracted = AppValidators.extractDobFromNationalId(val);
            setState(() {
              _touched = true;
              if (_dateOfBirth == null && extracted != null) {
                _dateOfBirth = extracted;
              }
            });
          },
        ),
        RequestDatePickerField(
          label: 'تاريخ الميلاد',
          value: _dateOfBirth,
          requiredField: true,
          errorText: _touched ? _dobError : null,
          onTap: _pickDob,
        ),
        Row(
          children: [
            Expanded(
              child: RequestTextField(
                label: 'التقدير التراكمي',
                controller: _gpaCtrl,
                readOnly: true,
                textDirection: TextDirection.ltr,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: RequestTextField(
                label: 'التقدير',
                controller: _overallGradeCtrl,
                readOnly: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPaymentReceiptSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _paymentFile != null
              ? AppColors.success.withValues(alpha: 0.4)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'صورة من دفع مصروفات طلب شهادة التخرج على موقع الـ UMS',
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.isDarkMode
                      ? AppColors.softDanger
                      : AppColors.dangerLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'إلزامي',
                  style: GoogleFonts.cairo(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: AppColors.danger,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'PDF / JPG / PNG – حتى 5MB',
            style: GoogleFonts.cairo(fontSize: 10, color: AppColors.textMuted),
          ),
          const SizedBox(height: 10),
          if (_paymentFile != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.isDarkMode
                    ? AppColors.softSuccess
                    : AppColors.successLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const AppIcon(
                    'checkCircle',
                    size: 16,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _paymentFile!,
                      style: GoogleFonts.cairo(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => setState(() => _paymentFile = null),
                    child: const AppIcon(
                      'trash',
                      size: 14,
                      color: AppColors.danger,
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _picking ? null : _pickPaymentProof,
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    _paymentFile != null ? AppColors.success : AppColors.blue,
                side: BorderSide(
                  color:
                      _paymentFile != null ? AppColors.success : AppColors.blue,
                ),
              ),
              child: Text(
                _picking
                    ? 'جاري اختيار الملف...'
                    : (_paymentFile != null ? 'تغيير الملف' : 'رفع الملف'),
                style: GoogleFonts.cairo(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      children: [
        Center(
          child: Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: AppColors.isDarkMode
                  ? AppColors.softSuccess
                  : AppColors.successLight,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const AppIcon(
              'award',
              size: 32,
              color: AppColors.success,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            'تم إرسال طلبك بنجاح',
            style: GoogleFonts.cairo(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: AppColors.text,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'رقم الطلب: $_submittedRequestId',
            style: GoogleFonts.cairo(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.blue,
            ),
          ),
        ),
        if (widget.onTrack != null) ...[
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'تتبع الطلب',
            onPressed: widget.onTrack,
          ),
        ],
      ],
    );
  }
}
