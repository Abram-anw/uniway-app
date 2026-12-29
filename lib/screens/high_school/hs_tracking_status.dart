import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/admission_application.dart';
import '../../repositories/admission_repository.dart';
import '../../services/file_upload_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icon.dart';
import '../../widgets/common.dart';
import 'hs_entry_application.dart';

/// شاشة نجاح تقديم طلب الالتحاق مع رقم الطلب الحقيقي المُولّد.
class HSSuccessScreen extends StatefulWidget {
  final VoidCallback onBack, onTrack;
  final String applicationNumber;

  const HSSuccessScreen({
    super.key,
    required this.onBack,
    required this.onTrack,
    this.applicationNumber = 'APP-2026-00123',
  });

  @override
  State<HSSuccessScreen> createState() => _HSSuccessScreenState();
}

class _HSSuccessScreenState extends State<HSSuccessScreen> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.card,
      child: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 8,
              right: 16,
              child: InkWell(
                onTap: widget.onBack,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.softBlue,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.center,
                  child: const AppIcon(
                    'arrowRight',
                    size: 18,
                    color: AppColors.blue,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      color: AppColors.isDarkMode
                          ? AppColors.softSuccess
                          : AppColors.successLight,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const AppIcon(
                      'checkCircle',
                      size: 38,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'تم إرسال طلبك بنجاح',
                    style: GoogleFonts.cairo(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'احتفظ برقم الطلب لمتابعة حالة طلبك',
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: AppColors.textSub,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: AppColors.softBlue,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.blue.withValues(alpha: 0.15),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'رقم الطلب',
                          style: GoogleFonts.cairo(
                            fontSize: 10,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.applicationNumber,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColors.blue,
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: widget.applicationNumber),
                            );
                            setState(() => _copied = true);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.blue,
                            side: const BorderSide(color: AppColors.blue),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          child: Text(
                            _copied ? 'تم النسخ' : 'نسخ',
                            style: GoogleFonts.cairo(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                    margin: const EdgeInsets.only(bottom: 22),
                    decoration: BoxDecoration(
                      color: AppColors.isDarkMode
                          ? AppColors.softWarning
                          : AppColors.warningLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'قيد المراجعة',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                  SecondaryButton(
                    label: 'تتبع الطلب',
                    onPressed: widget.onTrack,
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

/// شاشة إدخال الرقم القومي ورقم الطلب لتتبعه عبر AdmissionRepository.
class HSTrackScreen extends StatefulWidget {
  final String initialNationalId, initialApplicationNumber;
  final VoidCallback onBack;
  final void Function(String nationalId, String applicationNumber) onFound;
  final AdmissionApplication? localApplication;
  final AdmissionRepository admissionRepository;

  const HSTrackScreen({
    super.key,
    required this.initialNationalId,
    required this.initialApplicationNumber,
    required this.onBack,
    required this.onFound,
    this.localApplication,
    this.admissionRepository = const MockAdmissionRepository(),
  });

  @override
  State<HSTrackScreen> createState() => _HSTrackScreenState();
}

class _HSTrackScreenState extends State<HSTrackScreen> {
  late TextEditingController _idCtrl;
  late TextEditingController _appCtrl;
  String _state = 'idle';

  @override
  void initState() {
    super.initState();
    _idCtrl = TextEditingController(text: widget.initialNationalId);
    _appCtrl = TextEditingController(text: widget.initialApplicationNumber);
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _appCtrl.dispose();
    super.dispose();
  }

  bool get _idValid => RegExp(r'^\d{14}$').hasMatch(_idCtrl.text);
  bool get _appValid => RegExp(r'^APP-\d{4}-\d{5}$').hasMatch(_appCtrl.text);

  Future<void> _search() async {
    if (!_idValid || !_appValid) return;
    setState(() => _state = 'loading');
    final result = await widget.admissionRepository.trackApplication(
      nationalId: _idCtrl.text,
      applicationNumber: _appCtrl.text,
      localApplication: widget.localApplication,
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    if (result.isFailure) {
      setState(() => _state =
          result.error!.code == 'NOT_FOUND' ? 'not-found' : 'error');
      return;
    }
    widget.onFound(result.data!.nationalId, result.data!.applicationNumber);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(title: 'تتبع الطلب', onBack: widget.onBack),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'أدخل الرقم القومي ورقم الطلب لمعرفة حالة طلبك.',
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: AppColors.textSub,
                      height: 1.8,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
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
                          onChanged: (_) => setState(() => _state = 'idle'),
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
                        const SizedBox(height: 13),
                        Text(
                          'رقم الطلب',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSub,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _appCtrl,
                          onChanged: (v) => setState(() {
                            _appCtrl.value =
                                _appCtrl.value.copyWith(text: v.toUpperCase());
                            _state = 'idle';
                          }),
                          textAlign: TextAlign.right,
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            color: AppColors.text,
                          ),
                          decoration: InputDecoration(
                            hintText: 'APP-2026-00123',
                            hintStyle: GoogleFonts.cairo(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                            filled: true,
                            fillColor: AppColors.bg,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: _appCtrl.text.isNotEmpty && !_appValid
                                    ? AppColors.danger
                                    : AppColors.border,
                              ),
                            ),
                          ),
                        ),
                        if (_appCtrl.text.isNotEmpty && !_appValid)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'أدخل رقم الطلب بالصيغة الصحيحة',
                              style: GoogleFonts.cairo(
                                fontSize: 10,
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                        const SizedBox(height: 15),
                        PrimaryButton(
                          label: 'بحث',
                          onPressed:
                              (_idValid && _appValid && _state != 'loading')
                                  ? _search
                                  : null,
                        ),
                      ],
                    ),
                  ),
                  if (_state == 'loading') ...[
                    const SizedBox(height: 12),
                    ...List.generate(
                      3,
                      (i) => Container(
                        height: i == 0 ? 76 : 48,
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: AppColors.border.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                  if (_state == 'not-found')
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.isDarkMode
                            ? AppColors.softDanger
                            : AppColors.dangerLight,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.danger.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        children: [
                          const AppIcon(
                            'search',
                            size: 28,
                            strokeWidth: 1.7,
                            color: AppColors.danger,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'لم يتم العثور على طلب بهذه البيانات، تأكد من الرقم القومي ورقم الطلب.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.danger,
                              height: 1.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_state == 'error')
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          const AppIcon(
                            'alert',
                            size: 28,
                            strokeWidth: 1.8,
                            color: AppColors.danger,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'حدث خطأ، حاول مرة أخرى',
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: _search,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.blue,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9),
                              ),
                            ),
                            child: Text(
                              'إعادة المحاولة',
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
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

class _StatusCfg {
  final Color color, bg;
  final String icon, message;
  const _StatusCfg(this.color, this.bg, this.icon, this.message);
}

/// نتيجة تتبع طلب الالتحاق — تعرض اسم المتقدم وتاريخ التقديم الفعليين إن وُجدا.
class HSStatusScreen extends StatefulWidget {
  final String applicationNumber;
  final VoidCallback onBack;
  final AdmissionApplication? application;
  final ValueChanged<String>? onReuploaded;
  final FileUploadService fileUploadService;

  const HSStatusScreen({
    super.key,
    required this.applicationNumber,
    required this.onBack,
    this.application,
    this.onReuploaded,
    this.fileUploadService = const FileUploadService(),
  });

  @override
  State<HSStatusScreen> createState() => _HSStatusScreenState();
}

class _HSStatusScreenState extends State<HSStatusScreen> {
  String? _reuploadedFile;

  Future<void> _reupload() async {
    final result = await widget.fileUploadService.pickDocuments(
      maxFiles: 1,
      fallbackPrefix: 'nomination-card-updated',
    );
    if (!mounted) return;
    if (result.cancelled) return;
    if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error!)),
      );
      return;
    }
    final fileName = result.files.first.name;
    setState(() => _reuploadedFile = fileName);
    widget.onReuploaded?.call(fileName);
  }

  @override
  Widget build(BuildContext context) {
    final num = widget.applicationNumber;
    final matchingLocal = widget.application != null &&
            widget.application!.applicationNumber == num
        ? widget.application
        : null;
    final status =
        matchingLocal?.status ?? MockAdmissionRepository.resolveStatus(num);

    final cfg = switch (status) {
      AdmissionStatus.accepted => _StatusCfg(
          AppColors.success,
          AppColors.isDarkMode ? AppColors.softSuccess : AppColors.successLight,
          'checkCircle',
          'تم قبول طلبك، يرجى التوجه إلى الجامعة لاستكمال الإجراءات.',
        ),
      AdmissionStatus.rejected => _StatusCfg(
          AppColors.danger,
          AppColors.isDarkMode ? AppColors.softDanger : AppColors.dangerLight,
          'xCircle',
          'تم رفض الطلب لعدم مطابقة بطاقة الترشيح للبيانات المقدمة.',
        ),
      AdmissionStatus.needsInfo => _StatusCfg(
          AppColors.warning,
          AppColors.isDarkMode ? AppColors.softWarning : AppColors.warningLight,
          'alert',
          'بطاقة الترشيح غير واضحة، يرجى إعادة رفع صورة كاملة وواضحة.',
        ),
      AdmissionStatus.underReview => _StatusCfg(
          AppColors.blue,
          AppColors.softBlue,
          'clock',
          'طلبك قيد المراجعة من شئون الطلاب، يرجى الانتظار.',
        ),
    };

    final steps = [
      'تم استلام الطلب',
      'مراجعة بطاقة الترشيح',
      status == AdmissionStatus.accepted
          ? 'تم القبول'
          : status == AdmissionStatus.rejected
              ? 'تم الرفض'
              : 'القرار النهائي',
    ];

    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(title: 'نتيجة تتبع الطلب', onBack: widget.onBack),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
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
                          matchingLocal?.fullName ?? 'متقدم تجريبي',
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'رقم الطلب: $num',
                          style: GoogleFonts.cairo(
                            fontSize: 10,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Text(
                          'تاريخ التقديم: ${matchingLocal?.submittedAt ?? '06 أكتوبر 2026'}',
                          style: GoogleFonts.cairo(
                            fontSize: 10,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(18),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: cfg.bg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: cfg.color.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      children: [
                        AppIcon(cfg.icon, size: 30, color: cfg.color),
                        const SizedBox(height: 8),
                        Text(
                          status.labelAr,
                          style: GoogleFonts.cairo(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: cfg.color,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          cfg.message,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: AppColors.textSub,
                            height: 1.8,
                          ),
                        ),
                        if (status == AdmissionStatus.needsInfo)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _reupload,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: cfg.color,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  _reuploadedFile != null
                                      ? 'تم إعادة رفع: $_reuploadedFile'
                                      : 'إعادة رفع بطاقة الترشيح',
                                  style: GoogleFonts.cairo(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (status == AdmissionStatus.accepted)
                    const ApplicantDocumentsChecklist(),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'مراحل الطلب',
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(steps.length, (i) {
                          final done = i < 2 ||
                              (i == 2 &&
                                  (status == AdmissionStatus.accepted ||
                                      status == AdmissionStatus.rejected));
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 11),
                            child: Row(
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: done ? cfg.color : AppColors.border,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: done
                                      ? const AppIcon(
                                          'check',
                                          size: 10,
                                          strokeWidth: 2.5,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  steps[i],
                                  style: GoogleFonts.cairo(
                                    fontSize: 11,
                                    color: done
                                        ? AppColors.text
                                        : AppColors.textMuted,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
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
