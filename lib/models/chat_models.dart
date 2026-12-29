/// نماذج المحادثات (المساعد الذكي، الدكاترة، شؤون الطلاب).
class ChatMsg {
  final String role;
  final String text;
  final String? attachmentName;
  final DateTime? sentAt;

  const ChatMsg({
    required this.role,
    required this.text,
    this.attachmentName,
    this.sentAt,
  });

  bool get isUser => role == 'user';
}

class DoctorContact {
  final String id;
  final String name;
  final String courseName;
  final int unread;

  const DoctorContact({
    required this.id,
    required this.name,
    required this.courseName,
    required this.unread,
  });
}
