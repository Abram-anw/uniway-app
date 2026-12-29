import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/mock_seed_data.dart';
import '../../models/chat_models.dart';
import '../../services/file_upload_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icon.dart';
import '../../widgets/common.dart';

/// قائمة دكاترة المقررات المسجلة للتواصل معهم.
class StudentDoctorListScreen extends StatelessWidget {
  final ValueChanged<String> onSelect;
  final VoidCallback onBack;
  const StudentDoctorListScreen({
    super.key,
    required this.onSelect,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    const doctors = MockSeedData.doctors;
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'المحادثة مع الدكتور',
              sub: 'دكاترة مقرراتك المسجلة',
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: doctors.map((d) {
                  return InkWell(
                    onTap: () => onSelect(d.name),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 9),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.softBlue,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              d.name.replaceFirst('د. ', '')[0],
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w900,
                                color: AppColors.blue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d.name,
                                  style: GoogleFonts.cairo(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.text,
                                  ),
                                ),
                                Text(
                                  d.courseName,
                                  style: GoogleFonts.cairo(
                                    fontSize: 10,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (d.unread > 0)
                            Container(
                              width: 20,
                              height: 20,
                              margin: const EdgeInsets.only(left: 6),
                              decoration: const BoxDecoration(
                                color: AppColors.blue,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${d.unread}',
                                style: GoogleFonts.cairo(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          AppIcon(
                            'chevronLeft',
                            size: 14,
                            strokeWidth: 2,
                            color: AppColors.textMuted,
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

/// محادثة مباشرة بين الطالب والدكتور (مع دعم إرفاق ملف والتمرير التلقائي).
class ChatDoctorScreen extends StatefulWidget {
  final VoidCallback onBack;
  final String doctorName;
  final String studentFirstName;
  final FileUploadService fileUploadService;

  const ChatDoctorScreen({
    super.key,
    required this.onBack,
    this.doctorName = 'د. سارة القحطاني',
    this.studentFirstName = 'أبرام',
    this.fileUploadService = const FileUploadService(),
  });

  @override
  State<ChatDoctorScreen> createState() => _ChatDoctorScreenState();
}

class _ChatDoctorScreenState extends State<ChatDoctorScreen> {
  late final List<ChatMsg> _msgs;
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _msgs = [
      ChatMsg(
        role: 'bot',
        text: 'مرحباً ${widget.studentFirstName}، كيف يمكنني مساعدتك؟',
      ),
      const ChatMsg(
        role: 'user',
        text: 'دكتور، أريد الاستفسار عن درجة الواجب الثالث.',
      ),
      const ChatMsg(
        role: 'bot',
        text:
            'تفضل، الواجب الثالث تم رصد درجته 9/10 لأن هناك ملاحظة طفيفة على قسم التحليل. يمكنني مراجعتها مرة أخرى إذا أردت.',
      ),
    ];
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send({String? attachmentName}) {
    final q = _inputCtrl.text.trim();
    if (q.isEmpty && attachmentName == null) return;
    setState(() {
      _msgs.add(
        ChatMsg(
          role: 'user',
          text: attachmentName != null && q.isEmpty
              ? 'تم إرفاق ملف: $attachmentName'
              : q,
          attachmentName: attachmentName,
        ),
      );
      _inputCtrl.clear();
    });
    _scrollToBottom();
    Future.delayed(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      setState(() {
        _msgs.add(
          const ChatMsg(
            role: 'bot',
            text: 'شكراً على تواصلك. سأراجع الأمر وأرد عليك خلال 24 ساعة.',
          ),
        );
      });
      _scrollToBottom();
    });
  }

  Future<void> _attachFile() async {
    final result = await widget.fileUploadService.pickDocuments(
      maxFiles: 1,
      fallbackPrefix: 'attachment',
    );
    if (!mounted) return;
    if (result.cancelled) return;
    if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error!)),
      );
      return;
    }
    _send(attachmentName: result.files.first.name);
  }

  @override
  Widget build(BuildContext context) {
    final doctor = MockSeedData.doctors
        .where((d) => d.name == widget.doctorName)
        .firstOrNull;
    final courseLabel = doctor?.courseName ?? 'محادثة أكاديمية';

    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              color: AppColors.blue,
              child: Row(
                children: [
                  InkWell(
                    onTap: widget.onBack,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: const AppIcon(
                        'chevronRight',
                        size: 18,
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'د',
                      style:
                          GoogleFonts.cairo(fontSize: 16, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.doctorName,
                          style: GoogleFonts.cairo(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '$courseLabel · محادثة تجريبية',
                          style: GoogleFonts.cairo(
                            fontSize: 10,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: _scrollCtrl,
                padding: const EdgeInsets.all(16),
                children: _msgs.map((m) {
                  final isUser = m.isUser;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisAlignment: isUser
                          ? MainAxisAlignment.start
                          : MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (!isUser)
                          Container(
                            width: 28,
                            height: 28,
                            margin: const EdgeInsets.only(left: 8),
                            decoration: BoxDecoration(
                              color: AppColors.blue,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'د',
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isUser ? AppColors.blue : AppColors.card,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(14),
                                topRight: const Radius.circular(14),
                                bottomLeft: Radius.circular(isUser ? 4 : 14),
                                bottomRight: Radius.circular(isUser ? 14 : 4),
                              ),
                              border: !isUser
                                  ? Border.all(color: AppColors.border)
                                  : null,
                            ),
                            child: Text(
                              m.text,
                              style: GoogleFonts.cairo(
                                fontSize: 13,
                                height: 1.7,
                                color: isUser ? Colors.white : AppColors.text,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.card,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: _attachFile,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(
                        'file',
                        size: 17,
                        strokeWidth: 2,
                        color: AppColors.textSub,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: _send,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.blue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const AppIcon(
                        'send',
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: TextField(
                        controller: _inputCtrl,
                        textAlign: TextAlign.right,
                        onSubmitted: (_) => _send(),
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          color: AppColors.text,
                        ),
                        decoration: InputDecoration(
                          hintText: 'اكتب رسالتك...',
                          hintStyle: GoogleFonts.cairo(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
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
