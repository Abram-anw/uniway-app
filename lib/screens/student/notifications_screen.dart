import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/mock_seed_data.dart';
import '../../models/notification_item.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icon.dart';
import '../../widgets/common.dart';

/// شاشة الإشعارات: تدعم تحديد الإشعار كمقروء، تحديد الكل كمقروء، والانتقال للوجهة.
class NotificationsScreen extends StatelessWidget {
  final VoidCallback onBack;
  final List<AppNotification>? notifications;
  final ValueChanged<String>? onMarkRead;
  final VoidCallback? onMarkAllRead;
  final ValueChanged<String>? onOpenTarget;

  const NotificationsScreen({
    super.key,
    required this.onBack,
    this.notifications,
    this.onMarkRead,
    this.onMarkAllRead,
    this.onOpenTarget,
  });

  @override
  Widget build(BuildContext context) {
    final items = notifications ?? MockSeedData.notifications;
    final hasUnread = items.any((n) => !n.read);

    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            SimpleAppBar(
              title: 'الإشعارات',
              subtitle: hasUnread
                  ? '${items.where((n) => !n.read).length} غير مقروء'
                  : 'كل الإشعارات مقروءة',
              trailing: hasUnread && onMarkAllRead != null
                  ? TextButton(
                      onPressed: onMarkAllRead,
                      child: Text(
                        'قراءة الكل',
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.blue,
                        ),
                      ),
                    )
                  : null,
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final n = items[i];
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      onMarkRead?.call(n.id);
                      if (n.targetScreen != null && onOpenTarget != null) {
                        onOpenTarget!(n.targetScreen!);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: n.read ? AppColors.card : AppColors.softBlue,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: n.read
                              ? AppColors.border
                              : AppColors.blue.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.isDarkMode
                                  ? n.color.withValues(alpha: 0.18)
                                  : n.bg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: AppIcon(n.icon, size: 18, color: n.color),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        n.title,
                                        style: GoogleFonts.cairo(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.text,
                                        ),
                                      ),
                                    ),
                                    if (!n.read)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.blue,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  n.body,
                                  style: GoogleFonts.cairo(
                                    fontSize: 12,
                                    color: AppColors.textSub,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  n.time,
                                  style: GoogleFonts.cairo(
                                    fontSize: 10,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
