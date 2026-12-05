import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = CarePulseScope.of(context);
    final foreground = state.darkMode
        ? const Color(0xFFF5EADB)
        : const Color(0xFF172638);
    final muted = foreground.withValues(alpha: 0.68);

    return Scaffold(
      backgroundColor: state.backgroundColor,
      body: SafeArea(
        top: false,
        child: ValueListenableBuilder<List<CareNotification>>(
          valueListenable: CareNotificationStore.notifications,
          builder: (context, notifications, _) {
            final unreadCount = notifications
                .where((notification) => !notification.isRead)
                .length;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        state.translate('CARE / UPDATES'),
                        style: TextStyle(
                          color: state.accentColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              state.translate('Notifications'),
                              style: TextStyle(
                                color: foreground,
                                fontSize: 34,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (unreadCount > 0)
                            TextButton(
                              onPressed: CareNotificationStore.markAllRead,
                              child: Text(state.translate('Mark all as read')),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.translate(
                          'Updates about care requests and visits.',
                        ),
                        style: TextStyle(color: muted, height: 1.5),
                      ),
                      const SizedBox(height: 20),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: state.cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: state.accentColor.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: notifications.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 40,
                                  ),
                                  child: Text(
                                    state.translate('No notifications yet.'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: muted),
                                  ),
                                )
                              : Column(
                                  children: [
                                    for (
                                      var index = 0;
                                      index < notifications.length;
                                      index++
                                    ) ...[
                                      _NotificationTile(
                                        notification: notifications[index],
                                        foreground: foreground,
                                        muted: muted,
                                        onTap: () =>
                                            CareNotificationStore.markRead(
                                              notifications[index].id,
                                            ),
                                      ),
                                      if (index < notifications.length - 1)
                                        Divider(
                                          height: 1,
                                          color: foreground.withValues(
                                            alpha: 0.08,
                                          ),
                                        ),
                                    ],
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        state.translate(
                          'Notifications are saved only during this app session.',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.foreground,
    required this.muted,
    required this.onTap,
  });

  final CareNotification notification;
  final Color foreground;
  final Color muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final state = CarePulseScope.of(context);
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(notification.createdAt));

    return Material(
      color: notification.isRead
          ? Colors.transparent
          : state.accentColor.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Icon(
                  notification.type == 'Emergency_SOS'
                      ? Icons.emergency
                      : Icons.notifications_none,
                  color: notification.type == 'Emergency_SOS'
                      ? const Color(0xFFD85D4C)
                      : state.accentColor,
                  size: 20,
                ),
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
                            state.translate(notification.title),
                            style: TextStyle(
                              color: foreground,
                              fontWeight: notification.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: state.accentColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      state.translate(notification.body),
                      style: TextStyle(color: muted, height: 1.4),
                    ),
                    const SizedBox(height: 8),
                    Text(time, style: TextStyle(color: muted, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
