class SitePhoto {
  final String id;
  final String projectId;
  final String caption;
  final String activityCategory;
  final String imageUrl;
  final String uploadedBy;
  final DateTime createdAt;

  const SitePhoto({
    required this.id,
    required this.projectId,
    required this.caption,
    required this.activityCategory,
    required this.imageUrl,
    required this.uploadedBy,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'caption': caption,
        'activityCategory': activityCategory,
        'imageUrl': imageUrl,
        'uploadedBy': uploadedBy,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SitePhoto.fromJson(Map<String, dynamic> json) => SitePhoto(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        caption: (json['caption'] as String?) ?? '',
        activityCategory: (json['activityCategory'] as String?) ?? 'General',
        imageUrl: (json['imageUrl'] as String?) ?? '',
        uploadedBy: (json['uploadedBy'] as String?) ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class ProgressPost {
  final String id;
  final String projectId;
  final String authorName;
  final String caption;
  final List<String> photoUrls;
  final int likes;
  final List<String> comments;
  final DateTime createdAt;

  const ProgressPost({
    required this.id,
    required this.projectId,
    required this.authorName,
    required this.caption,
    required this.photoUrls,
    this.likes = 0,
    this.comments = const [],
    required this.createdAt,
  });

  ProgressPost copyWith({int? likes, List<String>? comments}) => ProgressPost(
        id: id,
        projectId: projectId,
        authorName: authorName,
        caption: caption,
        photoUrls: photoUrls,
        likes: likes ?? this.likes,
        comments: comments ?? this.comments,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'authorName': authorName,
        'caption': caption,
        'photoUrls': photoUrls,
        'likes': likes,
        'comments': comments,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ProgressPost.fromJson(Map<String, dynamic> json) => ProgressPost(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        authorName: json['authorName'] as String,
        caption: json['caption'] as String,
        photoUrls: List<String>.from((json['photoUrls'] as List?) ?? const []),
        likes: (json['likes'] as int?) ?? 0,
        comments: List<String>.from((json['comments'] as List?) ?? const []),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class ChatMessage {
  final String id;
  final String channelId;
  final String senderId;
  final String senderName;
  final String text;
  final bool isRead;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.channelId,
    required this.senderId,
    required this.senderName,
    required this.text,
    this.isRead = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'channelId': channelId,
        'senderId': senderId,
        'senderName': senderName,
        'text': text,
        'isRead': isRead,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        channelId: json['channelId'] as String,
        senderId: json['senderId'] as String,
        senderName: json['senderName'] as String,
        text: json['text'] as String,
        isRead: (json['isRead'] as bool?) ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class Announcement {
  final String id;
  final String projectId;
  final String title;
  final String body;
  final String authorName;
  final bool isOfficial;
  final bool isPinned;
  final DateTime createdAt;

  const Announcement({
    required this.id,
    required this.projectId,
    required this.title,
    required this.body,
    required this.authorName,
    this.isOfficial = false,
    this.isPinned = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'title': title,
        'body': body,
        'authorName': authorName,
        'isOfficial': isOfficial,
        'isPinned': isPinned,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Announcement.fromJson(Map<String, dynamic> json) => Announcement(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        authorName: json['authorName'] as String,
        isOfficial: (json['isOfficial'] as bool?) ?? false,
        isPinned: (json['isPinned'] as bool?) ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class DailyReport {
  final String id;
  final String projectId;
  final String dateKey;
  final String supervisorName;
  final int completedTasksCount;
  final int ongoingTasksCount;
  final int pendingTasksCount;
  final int presentWorkersCount;
  final String materialsSummary;
  final String issuesAndDelays;
  final String remarks;
  final DateTime createdAt;

  const DailyReport({
    required this.id,
    required this.projectId,
    required this.dateKey,
    required this.supervisorName,
    required this.completedTasksCount,
    required this.ongoingTasksCount,
    required this.pendingTasksCount,
    required this.presentWorkersCount,
    required this.materialsSummary,
    required this.issuesAndDelays,
    required this.remarks,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'dateKey': dateKey,
        'supervisorName': supervisorName,
        'completedTasksCount': completedTasksCount,
        'ongoingTasksCount': ongoingTasksCount,
        'pendingTasksCount': pendingTasksCount,
        'presentWorkersCount': presentWorkersCount,
        'materialsSummary': materialsSummary,
        'issuesAndDelays': issuesAndDelays,
        'remarks': remarks,
        'createdAt': createdAt.toIso8601String(),
      };

  factory DailyReport.fromJson(Map<String, dynamic> json) => DailyReport(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        dateKey: json['dateKey'] as String,
        supervisorName: json['supervisorName'] as String,
        completedTasksCount: (json['completedTasksCount'] as int?) ?? 0,
        ongoingTasksCount: (json['ongoingTasksCount'] as int?) ?? 0,
        pendingTasksCount: (json['pendingTasksCount'] as int?) ?? 0,
        presentWorkersCount: (json['presentWorkersCount'] as int?) ?? 0,
        materialsSummary: (json['materialsSummary'] as String?) ?? 'Not recorded',
        issuesAndDelays: (json['issuesAndDelays'] as String?) ?? 'None recorded',
        remarks: (json['remarks'] as String?) ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String category;
  final bool isRead;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    this.isRead = false,
    required this.createdAt,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        category: category,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'category': category,
        'isRead': isRead,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        category: (json['category'] as String?) ?? 'general',
        isRead: (json['isRead'] as bool?) ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
