enum NotificationType { job, course, internship, system }

extension NotificationTypeX on NotificationType {
  String get dbValue => name;

  static NotificationType fromDbValue(String value) {
    return NotificationType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => NotificationType.system,
    );
  }
}

class NotificationModel {
  final String id;
  final String title;
  final String subtitle;
  final DateTime time;
  final NotificationType type;
  bool read;

  NotificationModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.type,
    this.read = false,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] as String,
      title: (map['title'] as String?) ?? '',
      subtitle: (map['subtitle'] as String?) ?? '',
      time: DateTime.parse(map['created_at'] as String),
      type: NotificationTypeX.fromDbValue((map['type'] as String?) ?? 'system'),
      read: (map['read'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toInsertMap({required String userId}) => {
        'user_id': userId,
        'title': title,
        'subtitle': subtitle,
        'type': type.dbValue,
        'read': read,
      };
}
