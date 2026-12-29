import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/chat_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icon.dart';
import '../../widgets/common.dart';

/// محادثة الطالب مع شؤون الطلاب حول طلبه المحدد (مُصحّحة الاتجاه ومرتبطة برقم الطلب الحقيقي).
class ChatStudentAffairsScreen extends StatefulWidget {
  final VoidCallback onBack;
  final String requestId;

  const ChatStudentAffairsScreen({
    super.key,
    required this.onBack,
    this.requestId = 'REQ-2025-1048',
  });

  @override
  State<ChatStudentAffairsScreen> createState() =>
      _ChatStudentAffairsScreenState();
}

class _ChatStudentAffairsScreenState extends State<ChatStudentAffairsScreen> {
  late final List<ChatMsg> _messages;
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _messages = [
      const ChatMsg(
        role: 'user',
        text: 'مرحبًا، أرفقت المستندات المطلوبة للطلب.',
      ),
      ChatMsg(
        role: 'bot',
        text:
            'تم استلام المرفقات وربطها بالطلب ${widget.requestId}. سنراجع التفاصيل مع القسم المختص.',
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

  void _send() {
    final message = _inputCtrl.text.trim();
    if (message.isEmpty) return;
    setState(() {
      _messages.add(ChatMsg(role: 'user', text: message));
      _inputCtrl.clear();
    });
    _scrollToBottom();
    Future.delayed(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      setState(() {
        _messages.add(
          ChatMsg(
            role: 'bot',
            text:
                'شكرًا لتواصلك بخصوص الطلب ${widget.requestId}. سيتواصل معك موظف شؤون الطلاب خلال ساعات العمل الرسمية.',
          ),
        );
      });
      _scrollToBottom();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            BackHeader(
              title: 'شئون الطلاب',
              sub: '${widget.requestId} · محادثة تجريبية',
              onBack: widget.onBack,
            ),
            Expanded(
              child: ListView(
                controller: _scrollCtrl,
                padding: const EdgeInsets.all(16),
                children: _messages.map((msg) {
                  final fromStudent = msg.isUser;
                  return Align(
                    alignment: fromStudent
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.78,
                      ),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: fromStudent ? AppColors.blue : AppColors.card,
                        border: Border.all(
                          color:
                              fromStudent ? AppColors.blue : AppColors.border,
                        ),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(14),
                          topRight: const Radius.circular(14),
                          bottomLeft: Radius.circular(fromStudent ? 14 : 4),
                          bottomRight: Radius.circular(fromStudent ? 4 : 14),
                        ),
                      ),
                      child: Text(
                        msg.text,
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          height: 1.7,
                          color: fromStudent ? Colors.white : AppColors.text,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.card,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: TextField(
                        controller: _inputCtrl,
                        textAlign: TextAlign.right,
                        onSubmitted: (_) => _send(),
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          color: AppColors.text,
                        ),
                        decoration: InputDecoration(
                          hintText: 'اكتب رسالة...',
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
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _send,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 42,
                      height: 42,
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
