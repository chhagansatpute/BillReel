/// Category types for notification icons and tint colors.
enum NotificationType { reward, billApproved, offer, billSlot, referral, like }

/// Grouping sections displayed on [NotificationScreen].
enum NotificationSection { today, earlier }

/// Notification item parsed and validated from JSON.
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.type,
    required this.section,
    required this.isRead,
  });

  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final NotificationType type;
  final NotificationSection section;
  final bool isRead;

  static const Map<String, NotificationType> _typeMap = {
    'reward': NotificationType.reward,
    'billApproved': NotificationType.billApproved,
    'offer': NotificationType.offer,
    'billSlot': NotificationType.billSlot,
    'referral': NotificationType.referral,
    'like': NotificationType.like,
  };

  static const Map<String, NotificationSection> _sectionMap = {
    'today': NotificationSection.today,
    'earlier': NotificationSection.earlier,
  };

  /// Parses and validates a JSON object, returning `null` if required fields fail.
  static NotificationItem? tryFromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;

    final id = raw['id'];
    final title = raw['title'];
    final message = raw['message'];
    final timeAgo = raw['timeAgo'];
    final typeRaw = raw['type'];
    final sectionRaw = raw['section'];
    final isRead = raw['isRead'];

    if (id is! String || id.trim().isEmpty) return null;
    if (title is! String || title.trim().isEmpty) return null;
    if (message is! String || message.trim().isEmpty) return null;
    if (timeAgo is! String || timeAgo.trim().isEmpty) return null;
    if (typeRaw is! String || !_typeMap.containsKey(typeRaw)) return null;
    if (sectionRaw is! String || !_sectionMap.containsKey(sectionRaw)) {
      return null;
    }

    return NotificationItem(
      id: id.trim(),
      title: title.trim(),
      message: message.trim(),
      timeAgo: timeAgo.trim(),
      type: _typeMap[typeRaw]!,
      section: _sectionMap[sectionRaw]!,
      isRead: isRead is bool ? isRead : false,
    );
  }

  NotificationItem copyWith({bool? isRead}) {
    return NotificationItem(
      id: id,
      title: title,
      message: message,
      timeAgo: timeAgo,
      type: type,
      section: section,
      isRead: isRead ?? this.isRead,
    );
  }
}

/// Immutable UI state managed by [NotificationViewModel].
class NotificationUiState {
  const NotificationUiState({
    this.items = const <NotificationItem>[],
    this.isLoading = false,
    this.errorMessage,
    this.statusMessage,
  });

  final List<NotificationItem> items;
  final bool isLoading;
  final String? errorMessage;
  final String? statusMessage;

  List<NotificationItem> get todayItems => items
      .where((item) => item.section == NotificationSection.today)
      .toList(growable: false);

  List<NotificationItem> get earlierItems => items
      .where((item) => item.section == NotificationSection.earlier)
      .toList(growable: false);

  int get unreadCount => items.where((item) => !item.isRead).length;

  bool get hasUnread => unreadCount > 0;

  NotificationUiState copyWith({
    List<NotificationItem>? items,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return NotificationUiState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
    );
  }
}
