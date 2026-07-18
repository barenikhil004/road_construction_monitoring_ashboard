import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_helper.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../providers/notifications_provider.dart';
import '../../../data/models/notification_model.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notificationsState = context.watch<NotificationsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notifications Center',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Operational alerts, milestones, and system logs',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary,
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (notificationsState.unreadCount > 0)
                    TextButton.icon(
                      onPressed: () {
                        context.read<NotificationsProvider>().markAllAsRead();
                      },
                      icon: const Icon(Icons.done_all, size: 16, color: AppColors.accentAmber),
                      label: const Text(
                        'Mark All Read',
                        style: TextStyle(color: AppColors.accentAmber, fontSize: 12),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context.read<NotificationsProvider>().fetchNotifications(forceRefresh: true),
                  child: _buildStateContent(context, notificationsState),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStateContent(BuildContext context, NotificationsProvider state) {
    if (state.isLoading && state.notifications.isEmpty) {
      return _buildSkeletonLoading(context);
    }
    if (state.error != null && state.notifications.isEmpty) {
      return Center(child: Text('Error loading notifications: ${state.error}'));
    }
    if (state.notifications.isEmpty) {
      return _buildEmptyState(context);
    }
    return _buildNotificationsList(context, state.notifications);
  }

  Widget _buildSkeletonLoading(BuildContext context) {
    return ListView.separated(
      itemCount: 4,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return const SkeletonLoader(width: double.infinity, height: 75);
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'All Caught Up!',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('No recent system notifications or alerts.'),
        ],
      ),
    );
  }

  Widget _buildNotificationsList(
    BuildContext context,
    List<NotificationModel> list,
  ) {
    final sortedList = List<NotificationModel>.from(list)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: sortedList.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final alert = sortedList[index];
        return _NotificationTile(
          notification: alert,
          onTap: () {
            if (!alert.isRead) {
              context.read<NotificationsProvider>().markAsRead(alert.id);
            }
          },
        );
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const _NotificationTile({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    IconData iconData;
    Color iconColor;
    switch (notification.type.toLowerCase()) {
      case 'delay':
        iconData = Icons.warning_amber_rounded;
        iconColor = AppColors.statusDelayed;
        break;
      case 'milestone':
        iconData = Icons.check_circle_outline;
        iconColor = AppColors.statusCompleted;
        break;
      case 'budget':
        iconData = Icons.monetization_on_outlined;
        iconColor = AppColors.accentAmber;
        break;
      case 'system':
      default:
        iconData = Icons.info_outline;
        iconColor = AppColors.statusFoundation;
    }

    return Card(
      color: notification.isRead 
          ? Theme.of(context).cardTheme.color 
          : (isDark ? AppColors.primaryBlueLight : Colors.blue[50]?.withOpacity(0.4)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!notification.isRead)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 6, right: 8),
                  decoration: const BoxDecoration(
                    color: AppColors.statusFoundation,
                    shape: BoxShape.circle,
                  ),
                )
              else
                const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(iconData, color: iconColor, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: notification.isRead ? FontWeight.w600 : FontWeight.bold,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          DateHelper.formatTimeAgo(notification.timestamp),
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                fontSize: 10,
                                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      notification.message,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: notification.isRead
                                ? (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)
                                : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                          ),
                    ),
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
