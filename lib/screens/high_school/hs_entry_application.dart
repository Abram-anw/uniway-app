import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/admission_application.dart';
import '../../repositories/admission_repository.dart';
import '../../services/file_upload_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icon.dart';
import '../../widgets/common.dart';

const applicantRequiredDocuments = [
  'أصل شهادة الثانوية العامة مختومة بختم النسر',
  'صورة شهادة ميلاد حديثة',
  'بطاقة الترشيح',
  'صورة من البطاقة الشخصية',
  'صورة بطاقة ولي الأمر',
  'عدد 6 صور شخصية 4×6',
];

class ApplicantDocumentsChecklist extends StatelessWidget {
  const ApplicantDocumentsChecklist({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الأوراق المطلوبة عند التوجه للجامعة',
            style: GoogleFonts.cairo(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 10),
          ...applicantRequiredDocuments.asMap().entries.map((entry) {
            final isNominationCard = entry.key == 2;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    margin: const EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      color: AppColors.softBlue,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${entry.key + 1}',
                      style: GoogleFonts.cairo(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: AppColors.blue,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${entry.value}${isNominationCard ? ' (مرفوعة في نموذج التقديم)' : ''}',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        color: AppColors.textSub,
                        height: 1.7,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// نقطة دخول طالب الثانوية: تقديم طلب جديد أو تتبع طلب سابق.
class HSApplicantEntryScreen extends StatelessWidget {
  final VoidCallback onApply, onTrack, onBack;
  const HSApplicantEntryScreen({
    super.key,
    required this.onApply,
    required this.onTrack,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'طالب الثانوية',
              sub: 'اختر الخدمة التي تريدها',
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  InkWell(
                    onTap: onApply,
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 20,
                      ),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: AppColors.blue,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.17),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: const AppIcon(
                              'grad',
                              size: 24,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'تقديم طلب التحاق',
                                  style: GoogleFonts.cairo(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'قدّم طلبك برفع بطاقة الترشيح وبياناتك الأساسية.',
                                  style: GoogleFonts.cairo(
                                    fontSize: 11,
                                    color: Colors.white.withValues(alpha: 0.78),
                                    height: 1.7,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const AppIcon(
                            'chevronLeft',
                            size: 18,
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: onTrack,
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.blue, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.softBlue,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: const AppIcon(
                              'search',
                              size: 24,
                              color: AppColors.blue,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'تتبع الطلب',
                                  style: GoogleFonts.cairo(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.blue,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'لديك رقم طلب؟ تابع حالة طلبك الآن.',
                                  style: GoogleFonts.cairo(
                                    fontSize: 11,
                                    color: AppColors.textSub,
                                    height: 1.7,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const AppIcon(
                            'chevronLeft',
                            size: 18,
                            strokeWidth: 2.5,
                            color: AppColors.blue,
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

/// نموذج تقديم طلب التحاق لطالب قادم من الثانوية.
class HSApplicationScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback? onSubmitted;
  final ValueChanged<AdmissionApplication>? onApplicationCreated;
  final AdmissionRepository admissionRepository;
  final FileUploadService fileUploadService;

  const HSApplicationScreen({
    super.key,
    required this.onBack,
    this.onSubmitted,
    this.onApplicationCreated,
    this.admissionRepository = const MockAdmissionRepository(),
    this.fileUploadService = const FileUploadService(),
  });

  @override
  State<HSApplicationScreen> createState() => _HSApplicationScreenState();
}

class _HSApplicationScreenState extends State<HSApplicationScreen> {
  final _nameCtrl = TextEditingController();
  final _idCtrl = TextEditingController();
  String _file = '';
  bool _picking = false;
  bool _submitting = false;
  bool _confirm = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _idCtrl.dispose();
    super.dispose();
  }

  bool get _idValid => RegExp(r'^\d{14}$').hasMatch(_idCtrl.text);
  bool get _ready =>
      _nameCtrl.text.trim().isNotEmpty && _idValid && _file.isNotEmpty;

  Future<void> _pickFile() async {
    setState(() => _picking = true);
    final result = await widget.fileUploadService.pickDocuments(
      maxFiles: 1,
      fallbackPrefix: 'nomination-card',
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
    setState(() => _file = result.files.first.name);
  }

  Future<void> _submit() async {
    setState(() {
      _confirm = false;
      _submitting = true;
    });
    final res = await widget.admissionRepository.submitApplication(
      fullName: _nameCtrl.text,
      nationalId: _idCtrl.text,
      nominationCardFile: _file,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (res.isFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.error!.message)),
      );
      return;
    }
    widget.onApplicationCreated?.call(res.data!);
    widget.onSubmitted?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                BackHeader(
                  title: 'تقديم طلب التحاق',
                  sub: 'للطلاب القادمين من الثانوية',
                  onBack: widget.onBack,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: AppColors.softBlue,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'للتقديم تحتاج فقط إلى إدخال اسمك ورقمك القومي ورفع بطاقة الترشيح. لا تحتاج إلى إنشاء حساب.',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: AppColors.blue,
                            height: 1.8,
                          ),
                        ),
                      ),
                      const ApplicantDocumentsChecklist(),
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الاسم بالكامل',
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSub,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _nameCtrl,
                              onChanged: (_) => setState(() {}),
                              textAlign: TextAlign.right,
                              style: GoogleFonts.cairo(
                                fontSize: 13,
                                color: AppColors.text,
                              ),
                              decoration: InputDecoration(
                                hintText:
                                    'اكتب الاسم كما هو في بطاقة الرقم القومي',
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
                            const SizedBox(height: 13),
                            Text(
                              'الرقم القومي',
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSub,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _idCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(14),
                              ],
                              onChanged: (_) => setState(() {}),
                              textAlign: TextAlign.right,
                              style: GoogleFonts.cairo(
                                fontSize: 13,
                                color: AppColors.text,
                              ),
                              decoration: InputDecoration(
                                hintText: '14 رقمًا',
                                hintStyle: GoogleFonts.cairo(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                                filled: true,
                                fillColor: AppColors.bg,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                    color: _idCtrl.text.isNotEmpty && !_idValid
                                        ? AppColors.danger
                                        : AppColors.border,
                                  ),
                                ),
                              ),
                            ),
                            if (_idCtrl.text.isNotEmpty && !_idValid)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  'الرقم القومي يجب أن يتكون من 14 رقمًا',
                                  style: GoogleFonts.cairo(
                                    fontSize: 10,
                                    color: AppColors.danger,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _file.isNotEmpty
                                ? AppColors.success
                                : AppColors.border,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          children: [
                            AppIcon(
                              _file.isNotEmpty ? 'checkCircle' : 'upload',
                              size: 28,
                              strokeWidth: 1.8,
                              color: _file.isNotEmpty
                                  ? AppColors.success
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'رفع بطاقة الترشيح',
                              style: GoogleFonts.cairo(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.text,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'PDF / JPG / PNG – حتى 5MB',
                              style: GoogleFonts.cairo(
                                fontSize: 10,
                                color: AppColors.textMuted,
                              ),
                            ),
                            if (_file.isNotEmpty)
                              Container(
                                margin: const EdgeInsets.only(top: 12),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.isDarkMode
                                      ? AppColors.softSuccess
                                      : AppColors.successLight,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _file,
                                        style: GoogleFonts.cairo(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () => setState(() => _file = ''),
                                      child: const AppIcon(
                                        'trash',
                                        size: 14,
                                        strokeWidth: 2,
                                        color: AppColors.danger,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: ElevatedButton(
                                  onPressed: _picking ? null : _pickFile,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.softBlue,
                                    foregroundColor: AppColors.blue,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: Text(
                                    _picking
                                        ? 'جاري اختيار الملف...'
                                        : 'اختيار الملف',
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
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
                    label: _submitting ? 'جارٍ الإرسال...' : 'إرسال الطلب',
                    onPressed: (_ready && !_submitting)
                        ? () => setState(() => _confirm = true)
                        : null,
                  ),
                ),
              ],
            ),
            if (_confirm)
              ConfirmDialogOverlay(
                title: 'هل أنت متأكد من إرسال الطلب؟',
                body:
                    'تأكد من صحة الاسم والرقم القومي ووضوح بطاقة الترشيح قبل الإرسال.',
                confirmLabel: 'إرسال الطلب',
                onCancel: () => setState(() => _confirm = false),
                onConfirm: _submit,
              ),
          ],
        ),
      ),
    );
  }
}
