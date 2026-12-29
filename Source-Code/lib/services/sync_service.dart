import 'package:flutter/foundation.dart';

class SyncService extends ChangeNotifier {
  bool _isOnline = true;
  int _pendingChanges = 0;
  DateTime? _lastSyncedAt;

  bool get isOnline => _isOnline;
  int get pendingChanges => _pendingChanges;
  DateTime? get lastSyncedAt => _lastSyncedAt;

  void setOnline(bool online) {
    _isOnline = online;
    if (online && _pendingChanges > 0) {
      syncNow();
    } else {
      notifyListeners();
    }
  }

  void queueChange() {
    if (_isOnline) {
      _lastSyncedAt = DateTime.now();
    } else {
      _pendingChanges++;
    }
    notifyListeners();
  }

  Future<void> syncNow() async {
    if (!_isOnline) return;
    _pendingChanges = 0;
    _lastSyncedAt = DateTime.now();
    notifyListeners();
  }
}
