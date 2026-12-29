import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/validators.dart';
import '../../../models/it_request.dart';
import '../../../models/student_profile.dart';
import '../../../services/file_upload_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_icon.dart';
import '../../../widgets/common.dart';
import 'request_form_widgets.dart';

/// نموذج طلبات الدعم الفني (IT) المستقل — 12 حقلًا مع تحقق ومرفق اختياري.
class ITRequestFormScreen extends StatefulWidget {
  final StudentProfile profile;
  final VoidCallback onBack;
  final Future<ITSupportRequest> Function({
    required String studentName,
    required String universityId,
    required String nationalId,
    required String mobileNumber,
    required String universityEmail,
    required String problemCategory,
    required String affectedSystem,
    required String problemTitle,
    required String problemDescription,
    required String priority,
    required String preferredContactMethod,
    String? attachmentFileName,
  }) onSubmit;
  final FileUploadService fileUploadService;

  const ITRequestFormScreen({
    super.key,
    required this.profile,
    required this.onBack,
    required this.onSubmit,
    this.fileUploadService = const FileUploadService(),
  });

  @override
  State<ITRequestFormScreen> createState() => _ITRequestFormScreenState();
}

class _ITRequestFormScreenState extends State<ITRequestFormScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _universityIdCtrl;
  late final TextEditingController _nationalIdCtrl;
  late final TextEditingController _mobileCtrl;
  late final TextEditingController _emailCtrl;
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String? _category = itProblemCategories.first;
  String? _system = itAffectedSystems.first;
  String? _priority = itPriorities[1]; // متوسطة
  String _contactMethod = itContactMethods.last; // البريد الإلكتروني

  String? _attachmentName;
  bool _picking = false;
  bool _confirm = false;
  bool _submitting = false;
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _nameCtrl = TextEditingController(text: p.fullName);
    _universityIdCtrl = TextEditingController(text: p.studentId);
    _nationalIdCtrl = TextEditingController(text: p.nationalId ?? '');
    _mobileCtrl = TextEditingController(text: p.phone);
    _emailCtrl = TextEditingController(text: p.email);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _universityIdCtrl.dispose();
    _nationalIdCtrl.dispose();
    _mobileCtrl.dispose();
    _emailCtrl.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  String? get _mobileError =>
      AppValidators.validateEgyptianMobile(_mobileCtrl.text);
  String? get _titleError =>
      _titleCtrl.text.trim().isEmpty ? 'أدخل عنوان المشكلة' : null;
  String? get _descError =>
      _descCtrl.text.trim().isEmpty ? 'أدخل وصفًا واضحًا للمشكلة' : null;
  String? get _nationalIdError => _nationalIdCtrl.text.trim().isEmpty
      ? null
      : AppValidators.validateEgyptianNationalId(_nationalIdCtrl.text);

  bool get _ready =>
      _mobileError == null &&
      _nationalIdError == null &&
      _category != null &&
      _system != null &&
      _priority != null &&
      _titleError == null &&
      _descError == null;

  Future<void> _pickAttachment() async {
    setState(() => _picking = true);
    final result = await widget.fileUploadService.pickDocuments(
      maxFiles: 1,
      fallbackPrefix: 'it-screenshot',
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
    setState(() => _attachmentName = result.files.first.name);
  }

  Future<void> _confirmSubmit() async {
    setState(() {
      _confirm = false;
      _submitting = true;
    });
    await widget.onSubmit(
      studentName: _nameCtrl.text.trim(),
      universityId: _universityIdCtrl.text.trim(),
      nationalId: _nationalIdCtrl.text.trim(),
      mobileNumber: _mobileCtrl.text.trim(),
      universityEmail: _emailCtrl.text.trim(),
      problemCategory: _category!,
      affectedSystem: _system!,
      problemTitle: _titleCtrl.text.trim(),
      problemDescription: _descCtrl.text.trim(),
      priority: _priority!,
      preferredContactMethod: _contactMethod,
      attachmentFileName: _attachmentName,
    );
    if (mounted) setState(() => _submitting = false);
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
                  title: 'طلب دعم فني (IT)',
                  sub: 'نموذج مستقل لمشاكل الأنظمة والحسابات',
                  onBack: widget.onBack,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                    children: [
                      RequestFormSectionCard(
                        title: 'بيانات الطالب',
                        subtitle: 'مُسترجعة تلقائيًا من حسابك الجامعي',
                        icon: 'user',
                        children: [
                          RequestTextField(
                            label: 'اسم الطالب',
                            controller: _nameCtrl,
                            readOnly: true,
                            requiredField: true,
                          ),
                          RequestTextField(
                            label: 'الرقم الجامعي',
                            controller: _universityIdCtrl,
                            readOnly: true,
                            requiredField: true,
                            textDirection: TextDirection.ltr,
                          ),
                          RequestTextField(
                            label: 'الرقم القومي',
                            controller: _nationalIdCtrl,
                            readOnly:
                                (widget.profile.nationalId ?? '').isNotEmpty,
                            hint: '14 رقمًا مصريًا',
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(14),
                            ],
                            errorText: _nationalIdError,
                            onChanged: (_) => setState(() => _touched = true),
                          ),
                          RequestTextField(
                            label: 'رقم الموبايل',
                            controller: _mobileCtrl,
                            requiredField: true,
                            hint: '01012345678',
                            keyboardType: TextInputType.phone,
                            textDirection: TextDirection.ltr,
                            errorText: (_touched || _mobileCtrl.text.isNotEmpty)
                                ? _mobileError
                                : null,
                            onChanged: (_) => setState(() => _touched = true),
                          ),
                          RequestTextField(
                            label: 'البريد الإلكتروني الجامعي',
                            controller: _emailCtrl,
                            readOnly: widget.profile.email.isNotEmpty,
                            requiredField: true,
                            keyboardType: TextInputType.emailAddress,
                            textDirection: TextDirection.ltr,
                          ),
                        ],
                      ),
                      RequestFormSectionCard(
                        title: 'تفاصيل المشكلة التقنية',
                        icon: 'settings',
                        children: [
                          RequestDropdownField<String>(
                            label: 'نوع المشكلة',
                            value: _category,
                            items: itProblemCategories,
                            itemLabel: (s) => s,
                            requiredField: true,
                            onChanged: (v) => setState(() => _category = v),
                          ),
                          RequestDropdownField<String>(
                            label: 'النظام المتأثر',
                            value: _system,
                            items: itAffectedSystems,
                            itemLabel: (s) => s,
                            requiredField: true,
                            onChanged: (v) => setState(() => _system = v),
                          ),
                          RequestTextField(
                            label: 'عنوان المشكلة',
                            controller: _titleCtrl,
                            requiredField: true,
                            hint: 'مثال: عدم القدرة على تسجيل الدخول',
                            errorText: _touched ? _titleError : null,
                            onChanged: (_) => setState(() => _touched = true),
                          ),
                          RequestTextField(
                            label: 'وصف المشكلة',
                            controller: _descCtrl,
                            requiredField: true,
                            hint:
                                'اشرح المشكلة بالتفصيل ومتى ظهرت ورسالة الخطأ إن وجدت...',
                            maxLines: 4,
                            errorText: _touched ? _descError : null,
                            onChanged: (_) => setState(() => _touched = true),
                          ),
                          RequestDropdownField<String>(
                            label: 'درجة الأولوية',
                            value: _priority,
                            items: itPriorities,
                            itemLabel: (s) => s,
                            requiredField: true,
                            onChanged: (v) => setState(() => _priority = v),
                          ),
                        ],
                      ),
                      RequestFormSectionCard(
                        title: 'مرفقات وطريقة التواصل (اختياري)',
                        icon: 'file',
                        children: [
                          Text(
                            'صورة أو ملف يوضح المشكلة (PNG / JPG / JPEG / PDF – حتى 5MB)',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              color: AppColors.textSub,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (_attachmentName != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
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
                                      _attachmentName!,
                                      style: GoogleFonts.cairo(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () =>
                                        setState(() => _attachmentName = null),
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
                              onPressed: _picking ? null : _pickAttachment,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _attachmentName != null
                                    ? AppColors.success
                                    : AppColors.blue,
                                side: BorderSide(
                                  color: _attachmentName != null
                                      ? AppColors.success
                                      : AppColors.blue,
                                ),
                              ),
                              child: Text(
                                _picking
                                    ? 'جاري اختيار الملف...'
                                    : (_attachmentName != null
                                        ? 'تغيير المرفق'
                                        : 'إرفاق صورة أو ملف'),
                                style: GoogleFonts.cairo(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'طريقة التواصل المفضلة',
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: itContactMethods.map((method) {
                              final selected = _contactMethod == method;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    left: method == itContactMethods.first
                                        ? 8
                                        : 0,
                                  ),
                                  child: InkWell(
                                    onTap: () => setState(
                                      () => _contactMethod = method,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? AppColors.softBlue
                                            : AppColors.bg,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: selected
                                              ? AppColors.blue
                                              : AppColors.border,
                                          width: selected ? 1.4 : 1,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        method,
                                        style: GoogleFonts.cairo(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: selected
                                              ? AppColors.blue
                                              : AppColors.textSub,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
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
                    label: _submitting ? 'جارٍ الإرسال...' : 'إرسال طلب IT',
                    onPressed: (_ready && !_submitting)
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
                title: 'تأكيد إرسال طلب الدعم الفني',
                body:
                    'سيتم تسجيل البلاغ وإحالته إلى فريق الـ IT لمتابعته حسب الأولوية المختارة.',
                confirmLabel: 'إرسال الطلب',
                onCancel: () => setState(() => _confirm = false),
                onConfirm: _confirmSubmit,
              ),
          ],
        ),
      ),
    );
  }
}

/// شاشة تتبع وتفاصيل طلب الدعم الفني (IT) مع الحالات الستة.
class ITRequestDetailScreen extends StatelessWidget {
  final ITSupportRequest request;
  final VoidCallback onBack;

  const ITRequestDetailScreen({
    super.key,
    required this.request,
    required this.onBack,
  });

  Color _statusColor(ITRequestStatus status) {
    switch (status) {
      case ITRequestStatus.resolved:
      case ITRequestStatus.closed:
        return AppColors.success;
      case ITRequestStatus.needsInfo:
        return AppColors.danger;
      case ITRequestStatus.inProgress:
      case ITRequestStatus.underReview:
        return AppColors.warning;
      case ITRequestStatus.newRequest:
        return AppColors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(request.status);
    final bg = color.withValues(alpha: 0.14);

    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'تفاصيل طلب IT',
              sub: request.id,
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(15),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                request.problemTitle,
                                style: GoogleFonts.cairo(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.text,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                request.status.labelAr,
                                style: GoogleFonts.cairo(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: color,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${request.id} · ${request.createdAt}',
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  RequestFormSectionCard(
                    title: 'حالة الطلب',
                    icon: 'clock',
                    children: ITRequestStatus.values.map((st) {
                      final active = st == request.status;
                      final done =
                          request.statusHistory.contains(st.labelAr) || active;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: done ? color : AppColors.border,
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
                              st.labelAr,
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                fontWeight: active
                                    ? FontWeight.w900
                                    : FontWeight.w600,
                                color: done
                                    ? AppColors.text
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  RequestFormSectionCard(
                    title: 'ملخص البلاغ',
                    icon: 'info',
                    children: [
                      _infoRow('نوع المشكلة', request.problemCategory),
                      _infoRow('النظام المتأثر', request.affectedSystem),
                      _infoRow('درجة الأولوية', request.priority),
                      _infoRow(
                        'طريقة التواصل',
                        request.preferredContactMethod,
                      ),
                      if (request.attachmentFileName != null)
                        _infoRow('المرفق', request.attachmentFileName!),
                      const SizedBox(height: 6),
                      Text(
                        'الوصف',
                        style: GoogleFonts.cairo(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSub,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        request.problemDescription,
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          height: 1.6,
                          color: AppColors.text,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 11.5,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.cairo(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
