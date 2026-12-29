import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/mock_seed_data.dart';
import '../../models/notification_item.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icon.dart';
import '../../widgets/common.dart';

/// شاشة التذكيرات: مرتبطة بـ AppStateController لحفظ الاشتراكات محليًا والرجوع وفتح الإجراء.
class RemindersScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onNotif;
  final List<ReminderItem>? reminders;
  final ValueChanged<String>? onToggleReminder;
  final ValueChanged<int>? onOpenProcedure;

  const RemindersScreen({
    super.key,
    this.onBack,
    this.onNotif,
    this.reminders,
    this.onToggleReminder,
    this.onOpenProcedure,
  });

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  late List<ReminderItem> _localReminders;

  @override
  void initState() {
    super.initState();
    _localReminders = List.of(widget.reminders ?? MockSeedData.reminders);
  }

  List<ReminderItem> get _items => widget.reminders ?? _localReminders;

  String _urgLabel(int days) =>
      days <= 3 ? 'عاجل جداً' : days <= 10 ? 'قريب' : 'قادم';

  void _toggle(ReminderItem item) {
    if (widget.onToggleReminder != null) {
      widget.onToggleReminder!(item.id);
      return;
    }
    setState(() {
      final idx = _localReminders.indexWhere((r) => r.id == item.id);
      if (idx != -1) {
        _localReminders[idx] =
            _localReminders[idx].copyWith(subscribed: !item.subscribed);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final subscribedCount = items.where((r) => r.subscribed).length;
    final urgentCount =
        items.where((r) => r.subscribed && r.daysLeft <= 7).length;

    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            if (widget.onBack != null)
              BackHeader(
                title: 'التذكيرات',
                sub: 'المواعيد النهائية المسجلة',
                onBack: widget.onBack!,
                trailing: widget.onNotif == null
                    ? null
                    : InkWell(
                        onTap: widget.onNotif,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.softBlue,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          alignment: Alignment.center,
                          child: const AppIcon(
                            'bell',
                            size: 18,
                            color: AppColors.blue,
                          ),
                        ),
                      ),
              )
            else
              SimpleAppBar(
                title: 'التذكيرات',
                subtitle: 'المواعيد النهائية المسجلة',
                showNotif: true,
                onNotif: widget.onNotif,
              ),
            Container(
              color: AppColors.card,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: _statBox('$subscribedCount', 'مشترك', AppColors.blue),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statBox('$urgentCount', 'عاجل', AppColors.danger),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statBox('${items.length}', 'الكل', AppColors.textSub),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final r = items[i];
                  final sub = r.subscribed;
                  final color = AppColors.urgencyColor(r.urgency);
                  final bg = AppColors.urgencyBg(r.urgency);
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: r.procedureId != null && widget.onOpenProcedure != null
                        ? () => widget.onOpenProcedure!(r.procedureId!)
                        : null,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border(
                          top: BorderSide(
                            color: sub
                                ? color.withValues(alpha: 0.25)
                                : AppColors.border,
                          ),
                          bottom: BorderSide(
                            color: sub
                                ? color.withValues(alpha: 0.25)
                                : AppColors.border,
                          ),
                          left: BorderSide(
                            color: sub
                                ? color.withValues(alpha: 0.25)
                                : AppColors.border,
                          ),
                          right: BorderSide(
                            color: sub ? color : AppColors.border,
                            width: 4,
                          ),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      r.title,
                                      style: GoogleFonts.cairo(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.text,
                                        height: 1.5,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      r.dept,
                                      style: GoogleFonts.cairo(
                                        fontSize: 11,
                                        color: AppColors.blue,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              InkWell(
                                onTap: () => _toggle(r),
                                borderRadius: BorderRadius.circular(12),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  width: 42,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color:
                                        sub ? AppColors.blue : AppColors.border,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  alignment: sub
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: Container(
                                    width: 18,
                                    height: 18,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  AppIcon(
                                    'calendar',
                                    size: 12,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    r.deadline,
                                    style: GoogleFonts.cairo(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${_urgLabel(r.daysLeft)} · ${r.daysLeft} يوم',
                                  style: GoogleFonts.cairo(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: color,
                                  ),
                                ),
                              ),
                            ],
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

  Widget _statBox(String val, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Column(
        children: [
          Text(
            val,
            style: GoogleFonts.cairo(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.cairo(fontSize: 10, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
