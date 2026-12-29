import 'package:flutter/material.dart';

/// نماذج الإشعارات والتذكيرات.
class AppNotification {
  final String id;
  final String icon;
  final Color color;
  final Color bg;
  final String title;
  final String body;
  final String time;
  final bool read;
  final String? targetScreen;

  const AppNotification({
    required this.id,
    required this.icon,
    required this.color,
    required this.bg,
    required this.title,
    required this.body,
    required this.time,
    required this.read,
    this.targetScreen,
  });

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        icon: icon,
        color: color,
        bg: bg,
        title: title,
        body: body,
        time: time,
        read: read ?? this.read,
        targetScreen: targetScreen,
      );
}

class ReminderItem {
  final String id;
  final String title;
  final String dept;
  final String deadline;
  final String urgency;
  final int daysLeft;
  final bool subscribed;
  final int? procedureId;

  const ReminderItem({
    required this.id,
    required this.title,
    required this.dept,
    required this.deadline,
    required this.daysLeft,
    required this.subscribed,
    required this.urgency,
    this.procedureId,
  });

  ReminderItem copyWith({bool? subscribed}) => ReminderItem(
        id: id,
        title: title,
        dept: dept,
        deadline: deadline,
        daysLeft: daysLeft,
        subscribed: subscribed ?? this.subscribed,
        urgency: urgency,
        procedureId: procedureId,
      );
}
