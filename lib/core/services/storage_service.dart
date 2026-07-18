import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static const String _keyThemeMode = 'theme_mode';
  static const String _keyCachedProjects = 'cached_projects';
  static const String _keyReadNotifications = 'read_notifications';

  // Theme settings
  String getThemeMode() {
    return _prefs.getString(_keyThemeMode) ?? 'system';
  }

  Future<void> setThemeMode(String mode) async {
    await _prefs.setString(_keyThemeMode, mode);
  }

  // Cached Projects (Offline cache)
  String? getCachedProjects() {
    return _prefs.getString(_keyCachedProjects);
  }

  Future<void> cacheProjects(String jsonString) async {
    await _prefs.setString(_keyCachedProjects, jsonString);
  }

  // Notifications read state
  List<String> getReadNotifications() {
    return _prefs.getStringList(_keyReadNotifications) ?? [];
  }

  Future<void> markNotificationAsRead(String id) async {
    final list = getReadNotifications();
    if (!list.contains(id)) {
      list.add(id);
      await _prefs.setStringList(_keyReadNotifications, list);
    }
  }

  Future<void> clearCache() async {
    await _prefs.remove(_keyCachedProjects);
  }
}
