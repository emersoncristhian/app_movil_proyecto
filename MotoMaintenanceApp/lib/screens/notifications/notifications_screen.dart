import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/notification_item.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Notificaciones', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () {
              for (var n in state.notifications) {
                state.markNotificationAsRead(n.id);
              }
            },
            child: const Text('Marcar leídas', style: TextStyle(color: AppColors.accentOrange, fontSize: 13)),
          ),
        ],
      ),
      body: state.notifications.isEmpty
          ? const Center(
              child: Text('No tienes notificaciones pendientes', style: TextStyle(color: AppColors.textMuted)),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              itemCount: state.notifications.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final notif = state.notifications[i];

                Color iconColor;
                IconData icon;
                switch (notif.type) {
                  case NotificationType.alert:
                    iconColor = AppColors.statusRed;
                    icon = Icons.error_outline;
                    break;
                  case NotificationType.warning:
                    iconColor = AppColors.statusYellow;
                    icon = Icons.warning_amber_rounded;
                    break;
                  case NotificationType.success:
                    iconColor = AppColors.statusGreen;
                    icon = Icons.check_circle_outline;
                    break;
                  case NotificationType.info:
                    iconColor = AppColors.statusBlue;
                    icon = Icons.info_outline;
                    break;
                }

                return CustomCard(
                  onTap: () => state.markNotificationAsRead(notif.id),
                  padding: const EdgeInsets.all(16),
                  borderColor: notif.isRead ? null : iconColor.withOpacity(0.5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: iconColor.withOpacity(0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: iconColor, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notif.title,
                              style: TextStyle(
                                fontWeight: notif.isRead ? FontWeight.w600 : FontWeight.w700,
                                fontSize: 14.5,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notif.description,
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              notif.timeAgo,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      if (!notif.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: iconColor, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
