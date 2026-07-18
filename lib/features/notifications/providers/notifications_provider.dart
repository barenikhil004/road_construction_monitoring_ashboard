import 'package:flutter/material.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/repositories/project_repository.dart';

class NotificationsProvider extends ChangeNotifier {
  final ProjectRepository _repository;

  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _error;

  NotificationsProvider(this._repository) {
    // Avoid notifying during the widget build phase
    Future.microtask(() => fetchNotifications());
  }

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> fetchNotifications({bool forceRefresh = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notifications = await _repository.getNotifications(forceRefresh: forceRefresh);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _repository.markNotificationAsRead(id);
      _notifications = _notifications.map((n) {
        if (n.id == id) {
          return n.copyWith(isRead: true);
        }
        return n;
      }).toList();
      notifyListeners();
    } catch (_) {
      // Handle silently or log
    }
  }

  Future<void> markAllAsRead() async {
    try {
      for (var n in _notifications) {
        if (!n.isRead) {
          await _repository.markNotificationAsRead(n.id);
        }
      }
      _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
      notifyListeners();
    } catch (_) {
      // Handle silently
    }
  }
}
