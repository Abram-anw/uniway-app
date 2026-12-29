import 'package:flutter/material.dart';
import 'chatboot_screen.dart';

/// مُغلّف متوافق يعيد استخدام ChatbootScreen الموحّد لمنع تكرار شاشات المساعد الذكي.
class AssistantScreen extends StatelessWidget {
  final VoidCallback? onBack;

  const AssistantScreen({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    return ChatbootScreen(
      onBack: onBack ?? () => Navigator.of(context).maybePop(),
    );
  }
}
