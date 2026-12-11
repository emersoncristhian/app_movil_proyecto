enum NotificationType {
  warning,
  alert,
  success,
  info,
}

class NotificationItem {
  final String id;
  final String title;
  final String description;
  final String timeAgo;
  final NotificationType type;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.description,
    required this.timeAgo,
    required this.type,
    this.isRead = false,
  });

  static NotificationType typeFromDb(String? value) {
    switch (value) {
      case 'warning':
        return NotificationType.warning;
      case 'alert':
        return NotificationType.alert;
      case 'success':
        return NotificationType.success;
      default:
        return NotificationType.info;
    }
  }

  factory NotificationItem.fromMap(Map<String, dynamic> map) {
    final createdRaw = map['created_at'] as String?;
    String timeAgo = 'Reciente';
    if (createdRaw != null) {
      final dt = DateTime.tryParse(createdRaw)?.toLocal();
      if (dt != null) {
        final diff = DateTime.now().difference(dt);
        if (diff.inMinutes < 1) {
          timeAgo = 'Ahora';
        } else if (diff.inMinutes < 60) {
          timeAgo = 'Hace ${diff.inMinutes} min';
        } else if (diff.inHours < 24) {
          timeAgo = 'Hace ${diff.inHours} h';
        } else if (diff.inDays == 1) {
          timeAgo = 'Ayer';
        } else {
          timeAgo = 'Hace ${diff.inDays} días';
        }
      }
    }

    return NotificationItem(
      id: map['id'] as String,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      timeAgo: timeAgo,
      type: typeFromDb(map['type'] as String?),
      isRead: map['is_read'] == true || map['is_read'] == 1,
    );
  }
}
