import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/app_state.dart';
import '../models/notification_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationType? _filter;

  static const _filters = <String, NotificationType?>{
    'All': null,
    'Jobs': NotificationType.job,
    'Courses': NotificationType.course,
    'Internships': NotificationType.internship,
    'System': NotificationType.system,
  };

  IconData _iconFor(NotificationType t) {
    switch (t) {
      case NotificationType.job:
        return Icons.work_outline_rounded;
      case NotificationType.course:
        return Icons.menu_book_rounded;
      case NotificationType.internship:
        return Icons.badge_outlined;
      case NotificationType.system:
        return Icons.verified_outlined;
    }
  }

  Color _colorFor(NotificationType t) {
    switch (t) {
      case NotificationType.job:
        return AppColors.jobsFg;
      case NotificationType.course:
        return AppColors.trainingFg;
      case NotificationType.internship:
        return AppColors.internshipsFg;
      case NotificationType.system:
        return AppColors.certificateFg;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppState>(
      builder: (appState) {
        final items = _filter == null
            ? appState.notifications
            : appState.notifications.where((n) => n.type == _filter).toList();
        return _buildBody(context, appState, items);
      },
    );
  }

  Widget _buildBody(
      BuildContext context, AppState appState, List<NotificationModel> items) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Notifications',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final key = _filters.keys.elementAt(i);
                  final value = _filters[key];
                  final selected = value == _filter;
                  return ChoiceChip(
                    label: Text(key),
                    selected: selected,
                    onSelected: (_) => setState(() => _filter = value),
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.textDark,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                          color:
                              selected ? AppColors.primary : AppColors.border),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: items.isEmpty
                  ? const EmptyState(
                      icon: Icons.notifications_none_rounded,
                      title: 'No notifications',
                      message:
                          "You're all caught up. New updates about your jobs, courses and certificates will show up here.",
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 12),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final n = items[i];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: n.read
                                ? AppColors.card
                                : AppColors.primary.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: _colorFor(n.type).withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(_iconFor(n.type),
                                    color: _colorFor(n.type), size: 18),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(n.title,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13)),
                                    const SizedBox(height: 2),
                                    Text(n.subtitle,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textGrey)),
                                    const SizedBox(height: 4),
                                    Text(timeAgo(n.time),
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textGrey)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            if (items.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: appState.unreadNotificationCount == 0
                        ? null
                        : () => appState.markAllNotificationsRead(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Mark all as read'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
