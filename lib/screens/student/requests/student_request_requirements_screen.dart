import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/validators.dart';
import '../../../models/student_profile.dart';
import '../../../models/student_request.dart';
import '../../../services/file_upload_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_icon.dart';
import '../../../widgets/common.dart';
import 'request_form_widgets.dart';

/// نموذج طلبات شئون الطلاب الموحّد — يُعاد استخدامه لكل خدمات الشؤون مع قائمة المستندات الديناميكية.
class StudentRequestRequirementsScreen extends StatefulWidget {
  final StudentRequestType request;
  final VoidCallback onBack;
  final ValueChanged<Map<String, List<String>>> onSubmitted;
  final void Function(
    Map<String, List<String>> uploadedFiles,
    StudentAffairsFormData formData,
  )? onSubmittedWithForm;
  final StudentProfile? profile;
  final FileUploadService fileUploadService;
  final bool militaryEducationPassed;

  const StudentRequestRequirementsScreen({
    super.key,
    required this.request,
    required this.onBack,
    required this.onSubmitted,
    this.onSubmittedWithForm,
    this.profile,
    this.fileUploadService = const FileUploadService(),
    this.militaryEducationPassed = mockMilitaryEducationPassed,
  });

  @override
  State<StudentRequestRequirementsScreen> createState() =>
      _StudentRequestRequirementsScreenState();
}

class _StudentRequestRequirementsScreenState
    extends State<StudentRequestRequirementsScreen> {
  // حقول النموذج الموحّد لشئون الطلاب
  late final TextEditingController _nameCtrl;
  late final TextEditingController _universityIdCtrl;
  late final TextEditingController _nationalIdCtrl;
  late final TextEditingController _mobileCtrl;
  late final TextEditingController _requestTypeCtrl;
  late final TextEditingController _detailsCtrl;
  DateTime? _dateOfBirth;

  // حالة رفع المستندات
  final Map<int, String> _fileStates = {};
  final Map<int, List<String>> _files = {};
  bool _confirm = false;
  bool _touched = false;

  bool get _hasAccountName =>
      (widget.profile?.fullName ?? '').trim().isNotEmpty;
  bool get _hasAccountId => (widget.profile?.studentId ?? '').trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _nameCtrl = TextEditingController(text: p?.fullName ?? '');
    _universityIdCtrl = TextEditingController(text: p?.studentId ?? '');
    _nationalIdCtrl = TextEditingController(text: p?.nationalId ?? '');
    _mobileCtrl = TextEditingController(text: p?.phone ?? '');
    _requestTypeCtrl = TextEditingController(text: widget.request.titleAr);
    _detailsCtrl = TextEditingController();
    _dateOfBirth = p?.dateOfBirth;
  }

  @override
  void didUpdateWidget(covariant StudentRequestRequirementsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.request.id != widget.request.id) {
      _requestTypeCtrl.text = widget.request.titleAr;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _universityIdCtrl.dispose();
    _nationalIdCtrl.dispose();
    _mobileCtrl.dispose();
    _requestTypeCtrl.dispose();
    _detailsCtrl.dispose();
    super.dispose();
  }

  List<RequestItem> get _uploadItems => widget.request.uploadItems.toList();

  int get _completed => _uploadItems.where((item) {
        final index = widget.request.items.indexOf(item);
        final files = _files[index] ?? const <String>[];
        return files.length >= item.maxFiles;
      }).length;

  String? get _nameError =>
      _nameCtrl.text.trim().isEmpty ? 'أدخل اسم الطالب' : null;
  String? get _nationalIdError =>
      AppValidators.validateEgyptianNationalId(_nationalIdCtrl.text);
  String? get _mobileError =>
      AppValidators.validateEgyptianMobile(_mobileCtrl.text);
  String? get _dobError => _dateOfBirth == null ? 'اختر تاريخ الميلاد' : null;

  bool get _formValid =>
      _nameError == null &&
      _nationalIdError == null &&
      _mobileError == null &&
      _dobError == null;

  bool get _docsReady {
    if (!widget.request.items.every(
      (item) => item.kind != 'condition' || widget.militaryEducationPassed,
    )) {
      return false;
    }
    for (final item in _uploadItems) {
      final index = widget.request.items.indexOf(item);
      final files = _files[index] ?? const <String>[];
      if (files.length < item.maxFiles) return false;
    }
    return _uploadItems.isNotEmpty;
  }

  bool get _ready => _formValid && _docsReady;

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final initial = _dateOfBirth ?? DateTime(now.year - 20, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year - 15, 12, 31),
      helpText: 'اختر تاريخ الميلاد',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
    );
    if (picked != null && mounted) {
      setState(() => _dateOfBirth = picked);
    }
  }

  Future<void> _upload(int index) async {
    final item = widget.request.items[index];
    setState(() => _fileStates[index] = 'uploading');
    final result = await widget.fileUploadService.pickDocuments(
      maxFiles: item.maxFiles,
      fallbackPrefix: item.id,
    );
    if (!mounted) return;
    if (result.cancelled) {
      setState(() {
        _fileStates[index] =
            (_files[index]?.isNotEmpty ?? false) ? 'uploaded' : 'empty';
      });
      return;
    }
    if (result.error != null) {
      setState(() {
        _fileStates[index] =
            (_files[index]?.isNotEmpty ?? false) ? 'uploaded' : 'empty';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error!)),
      );
      return;
    }
    setState(() {
      _files[index] = result.files.map((f) => f.name).toList();
      _fileStates[index] = 'uploaded';
    });
  }

  void _previewFile(String fileName) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(
          'معاينة الملف',
          style: GoogleFonts.cairo(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
        ),
        content: Text(
          'اسم الملف: $fileName\n\nملاحظة: في النسخة الحالية يتم عرض بيانات الملف محليًا قبل ربط التخزين السحابي.',
          style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textSub),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إغلاق', style: GoogleFonts.cairo()),
          ),
        ],
      ),
    );
  }

  void _submit() {
    final uploadedFiles = <String, List<String>>{};
    for (final entry in widget.request.items.asMap().entries) {
      final files = _files[entry.key];
      if (files != null && files.isNotEmpty) {
        uploadedFiles[entry.value.id] = List.unmodifiable(files);
      }
    }
    final formData = StudentAffairsFormData(
      studentName: _nameCtrl.text.trim(),
      universityId: _universityIdCtrl.text.trim(),
      nationalId: _nationalIdCtrl.text.trim(),
      dateOfBirth:
          _dateOfBirth == null ? '' : AppValidators.formatDate(_dateOfBirth!),
      requestTypeId: widget.request.id,
      requestTypeTitle: widget.request.titleAr,
      mobileNumber: _mobileCtrl.text.trim(),
      details: _detailsCtrl.text.trim(),
    );
    setState(() => _confirm = false);
    if (widget.onSubmittedWithForm != null) {
      widget.onSubmittedWithForm!(Map.unmodifiable(uploadedFiles), formData);
    } else {
      widget.onSubmitted(Map.unmodifiable(uploadedFiles));
    }
  }

  @override
  Widget build(BuildContext context) {
    final reqs = widget.request.items;
    final progress =
        _uploadItems.isEmpty ? 0.0 : _completed / _uploadItems.length;
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                BackHeader(
                  title: widget.request.titleAr,
                  sub: 'نموذج طلبات شئون الطلاب الموحّد',
                  onBack: widget.onBack,
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'تم رفع $_completed من ${_uploadItems.length} مستندات مطلوبة',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              color: AppColors.textSub,
                            ),
                          ),
                          Text(
                            '${(progress * 100).round()}%',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.blue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: AppColors.border,
                          color:
                              _docsReady ? AppColors.success : AppColors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                    children: [
                      _buildUnifiedStudentAffairsForm(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColors.isDarkMode
                              ? AppColors.softWarning
                              : AppColors.warningLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          children: [
                            const AppIcon(
                              'alert',
                              size: 17,
                              strokeWidth: 2,
                              color: AppColors.warning,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'يجب استكمال البيانات الأساسية ورفع جميع المستندات الإلزامية قبل إرسال الطلب.',
                                style: GoogleFonts.cairo(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...List.generate(reqs.length, (i) {
                        final r = reqs[i];
                        if (r.kind == 'condition') {
                          return _buildCondition(r);
                        }
                        return _buildUploadCard(i, r);
                      }),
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
                    label: 'إرسال الطلب',
                    onPressed: _ready
                        ? () {
                            setState(() {
                              _touched = true;
                              _confirm = true;
                            });
                          }
                        : null,
                  ),
                ),
              ],
            ),
            if (_confirm)
              ConfirmDialogOverlay(
                title: 'هل أنت متأكد من إرسال الطلب؟',
                body:
                    'سيتم إرسال بيانات "${widget.request.titleAr}" والمستندات إلى شئون الطلاب للمراجعة.',
                confirmLabel: 'إرسال الطلب',
                onCancel: () => setState(() => _confirm = false),
                onConfirm: _submit,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnifiedStudentAffairsForm() {
    return RequestFormSectionCard(
      title: 'البيانات الأساسية للطلب',
      subtitle: 'نموذج موحّد لجميع طلبات شئون الطلاب',
      icon: 'user',
      children: [
        RequestTextField(
          label: 'نوع الطلب',
          controller: _requestTypeCtrl,
          readOnly: true,
          requiredField: true,
        ),
        RequestTextField(
          label: 'اسم الطالب',
          controller: _nameCtrl,
          readOnly: _hasAccountName,
          requiredField: true,
          hint: 'أدخل اسم الطالب بالكامل',
          errorText: _touched ? _nameError : null,
          onChanged: (_) => setState(() => _touched = true),
        ),
        RequestTextField(
          label: 'الرقم الجامعي',
          controller: _universityIdCtrl,
          readOnly: _hasAccountId,
          hint: 'الرقم الجامعي',
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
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
          label: 'تفاصيل الطلب (اختياري)',
          controller: _detailsCtrl,
          hint: 'أضف أي ملاحظات أو تفاصيل إضافية تخص طلبك...',
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildCondition(RequestItem r) {
    final passed = widget.militaryEducationPassed;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: passed
            ? (AppColors.isDarkMode
                ? AppColors.softSuccess
                : AppColors.successLight)
            : (AppColors.isDarkMode
                ? AppColors.softDanger
                : AppColors.dangerLight),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: passed ? AppColors.success : AppColors.danger,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon(
                passed ? 'checkCircle' : 'alert',
                size: 18,
                color: passed ? AppColors.success : AppColors.danger,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  r.labelAr,
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
              ),
            ],
          ),
          if (!passed) ...[
            const SizedBox(height: 6),
            Text(
              'لا يمكنك تقديم هذا الطلب حاليًا لأنك لم تستوفِ هذا الشرط.',
              style: GoogleFonts.cairo(
                fontSize: 11,
                color: AppColors.danger,
                height: 1.6,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUploadCard(int i, RequestItem r) {
    final state = _fileStates[i] ?? 'empty';
    final files = _files[i] ?? const <String>[];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: state == 'uploaded'
              ? AppColors.success.withValues(alpha: 0.35)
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
                  r.labelAr,
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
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
          if (r.hintAr != null) ...[
            const SizedBox(height: 5),
            Text(
              r.hintAr!,
              style: GoogleFonts.cairo(
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
          ],
          if (r.copiesNote != null) ...[
            const SizedBox(height: 5),
            Text(
              r.copiesNote!,
              style: GoogleFonts.cairo(fontSize: 10, color: AppColors.textSub),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            'PDF / JPG / PNG – حتى 5MB',
            style: GoogleFonts.cairo(fontSize: 10, color: AppColors.textMuted),
          ),
          const SizedBox(height: 10),
          if (state == 'uploading')
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'جاري اختيار الملف...',
                  style: GoogleFonts.cairo(
                    fontSize: 10,
                    color: AppColors.blue,
                  ),
                ),
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            )
          else if (state == 'uploaded')
            ...files.map(
              (file) => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                margin: const EdgeInsets.only(bottom: 6),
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
                      strokeWidth: 2,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        file,
                        style: GoogleFonts.cairo(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => _previewFile(file),
                      child: const AppIcon(
                        'eye',
                        size: 14,
                        strokeWidth: 2,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _files.remove(i);
                          _fileStates[i] = 'empty';
                        });
                      },
                      child: const AppIcon(
                        'trash',
                        size: 14,
                        strokeWidth: 2,
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (state != 'uploading')
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _upload(i),
                style: OutlinedButton.styleFrom(
                  foregroundColor:
                      state == 'uploaded' ? AppColors.success : AppColors.blue,
                  backgroundColor:
                      state == 'uploaded' ? AppColors.card : AppColors.softBlue,
                  side: BorderSide(
                    color: state == 'uploaded'
                        ? AppColors.success
                        : AppColors.blue,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  state == 'uploaded' ? 'تغيير الملف' : 'رفع الملف',
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
