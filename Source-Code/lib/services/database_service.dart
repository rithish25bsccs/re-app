import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/operations_models.dart';
import '../models/project_models.dart';
import '../models/social_models.dart';

class DatabaseService extends ChangeNotifier {
  static const _storageKey = 'sitesupervisor_db_v1';

  final List<Project> projects = [];
  final List<SiteTask> tasks = [];
  final List<Worker> workers = [];
  final List<AttendanceRecord> attendance = [];
  final List<MaterialItem> materials = [];
  final List<MaterialUsage> materialUsages = [];
  final List<SitePhoto> photos = [];
  final List<ProgressPost> posts = [];
  final List<ChatMessage> messages = [];
  final List<Announcement> announcements = [];
  final List<DailyReport> reports = [];
  final List<AppNotification> notifications = [];

  bool _loaded = false;
  bool get isLoaded => _loaded;

  DatabaseService() {
    load();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        _decodeList(data['projects'], projects, Project.fromJson);
        _decodeList(data['tasks'], tasks, SiteTask.fromJson);
        _decodeList(data['workers'], workers, Worker.fromJson);
        _decodeList(data['attendance'], attendance, AttendanceRecord.fromJson);
        _decodeList(data['materials'], materials, MaterialItem.fromJson);
        _decodeList(data['materialUsages'], materialUsages, MaterialUsage.fromJson);
        _decodeList(data['photos'], photos, SitePhoto.fromJson);
        _decodeList(data['posts'], posts, ProgressPost.fromJson);
        _decodeList(data['messages'], messages, ChatMessage.fromJson);
        _decodeList(data['announcements'], announcements, Announcement.fromJson);
        _decodeList(data['reports'], reports, DailyReport.fromJson);
        _decodeList(data['notifications'], notifications, AppNotification.fromJson);
      } catch (_) {
        // Ignore corrupted cache and start clean.
      }
    }
    _loaded = true;
    notifyListeners();
  }

  void _decodeList<T>(dynamic raw, List<T> target, T Function(Map<String, dynamic>) fromJson) {
    target.clear();
    if (raw is List) {
      for (final item in raw) {
        if (item is Map<String, dynamic>) {
          target.add(fromJson(item));
        }
      }
    }
  }

  Future<void> persist() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = {
      'projects': projects.map((e) => e.toJson()).toList(),
      'tasks': tasks.map((e) => e.toJson()).toList(),
      'workers': workers.map((e) => e.toJson()).toList(),
      'attendance': attendance.map((e) => e.toJson()).toList(),
      'materials': materials.map((e) => e.toJson()).toList(),
      'materialUsages': materialUsages.map((e) => e.toJson()).toList(),
      'photos': photos.map((e) => e.toJson()).toList(),
      'posts': posts.map((e) => e.toJson()).toList(),
      'messages': messages.map((e) => e.toJson()).toList(),
      'announcements': announcements.map((e) => e.toJson()).toList(),
      'reports': reports.map((e) => e.toJson()).toList(),
      'notifications': notifications.map((e) => e.toJson()).toList(),
    };
    await prefs.setString(_storageKey, jsonEncode(payload));
    notifyListeners();
  }

  List<Project> projectsForUser(String userId) {
    return projects
        .where((p) => p.createdBy == userId || p.memberIds.contains(userId))
        .toList();
  }

  void addNotification(String title, String body, {String category = 'general'}) {
    notifications.insert(
      0,
      AppNotification(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        body: body,
        category: category,
        createdAt: DateTime.now(),
      ),
    );
  }
}
