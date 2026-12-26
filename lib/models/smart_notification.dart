enum NotificationKind {
  morningBrief,
  streakRisk,
  milestone,
  adaptiveLevelUp,
  miniProjectUnlocked,
  smartNudge,
}

extension NotificationKindExt on NotificationKind {
  String get tag {
    switch (this) {
      case NotificationKind.morningBrief:
        return 'Daily Brief';
      case NotificationKind.streakRisk:
        return 'Streak Guard';
      case NotificationKind.milestone:
        return 'Milestone';
      case NotificationKind.adaptiveLevelUp:
        return 'Level Up';
      case NotificationKind.miniProjectUnlocked:
        return 'Mini-Project';
      case NotificationKind.smartNudge:
        return 'Smart Nudge';
    }
  }
}

class SmartNotification {
  final String id;
  final String title;
  final String body;
  final NotificationKind kind;
  final DateTime timestamp;
  final bool isRead;

  const SmartNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.kind,
    required this.timestamp,
    this.isRead = false,
  });

  SmartNotification copyWith({bool? isRead}) {
    return SmartNotification(
      id: id,
      title: title,
      body: body,
      kind: kind,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'kind': kind.name,
        'timestamp': timestamp.toIso8601String(),
        'isRead': isRead,
      };

  factory SmartNotification.fromJson(Map<String, dynamic> json) {
    final kName = json['kind'] as String? ?? 'smartNudge';
    return SmartNotification(
      id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      kind: NotificationKind.values.firstWhere(
        (e) => e.name == kName,
        orElse: () => NotificationKind.smartNudge,
      ),
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}
