import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/app_notification_model.dart';
import '../../providers/notification_provider.dart';
import '../../services/notification_navigation_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().fetchNotifications();
    });
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'new_message':
        return Icons.chat_rounded;
      case 'order_assigned':
      case 'order_ready':
        return Icons.build_circle_rounded;
      case 'booking_created':
      case 'booking_confirmed':
      case 'booking_rejected':
      case 'booking_rescheduled':
        return Icons.calendar_month_rounded;
      case 'technical_report_submitted':
        return Icons.assignment_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'new_message':
        return AppTheme.blue;
      case 'order_assigned':
      case 'order_ready':
        return AppTheme.green;
      case 'booking_created':
      case 'booking_confirmed':
      case 'booking_rejected':
      case 'booking_rescheduled':
        return AppTheme.amber;
      case 'technical_report_submitted':
        return Colors.purple;
      default:
        return AppTheme.textMutedColor(context);
    }
  }

  String _formatDate(AppNotificationModel n) {
    final date = n.createdAtDate;
    if (date == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final notifDay = DateTime(date.year, date.month, date.day);
    final time = DateFormat('HH:mm').format(date.toLocal());

    if (notifDay == today) return 'Hoy - $time';
    if (notifDay == today.subtract(const Duration(days: 1))) {
      return 'Ayer - $time';
    }
    return '${DateFormat('dd/MM/yyyy').format(date.toLocal())} - $time';
  }

  void _onTapNotification(AppNotificationModel n) {
    context.read<NotificationProvider>().markAsRead(n.id);

    // Deep-link: citas, órdenes, reportes y chat navegan al recurso exacto
    final data = n.data;
    if (data != null) {
      final handled = NotificationNavigationService(
        GoRouterNotificationNavigator(GoRouter.of(context)),
      ).handleData({...data, 'type': n.type});
      if (handled) return;
    }

    if (n.type == 'new_message') {
      context.push(
        '/chat',
        extra: {
          'contactId': data?['contact_id'] ?? 'admin',
          'contactName': 'Chat',
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgColor(context),
      appBar: AppBar(
        backgroundColor: AppTheme.appBarColor(context),
        foregroundColor: AppTheme.textColor(context),
        title: Text(
          'Notificaciones',
          style: GoogleFonts.rajdhani(
            color: AppTheme.textColor(context),
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, provider, _) {
              if (provider.unreadCount == 0) return const SizedBox.shrink();
              return TextButton(
                onPressed: provider.markAllAsRead,
                child: Text(
                  'Marcar todas',
                  style: GoogleFonts.dmSans(
                    color: AppTheme.green,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.notifications.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.green),
            );
          }

          if (provider.notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    size: 64,
                    color: AppTheme.textMutedColor(context),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No tienes notificaciones',
                    style: GoogleFonts.dmSans(
                      color: AppTheme.textMutedColor(context),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: AppTheme.green,
            onRefresh: provider.fetchNotifications,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.notifications.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final n = provider.notifications[index];
                final color = _colorForType(n.type);
                return Card(
                  color: AppTheme.cardColor(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: AppTheme.borderColor(context)),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    leading: Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(_iconForType(n.type), color: color, size: 22),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            n.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.dmSans(
                              color: AppTheme.textColor(context),
                              fontWeight: n.isRead
                                  ? FontWeight.w600
                                  : FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!n.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppTheme.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          n.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.dmSans(
                            color: AppTheme.textMutedColor(context),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(n),
                          style: GoogleFonts.dmSans(
                            color: AppTheme.textMutedColor(context),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    onTap: () => _onTapNotification(n),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
