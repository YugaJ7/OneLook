import 'dart:convert';

import 'package:onelook/data/models/notification_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists [NotificationSettings] in [SharedPreferences] as a single JSON
/// string.
class NotificationSettingsRepository {
  static const String _storageKey = 'notification_settings';

  Future<NotificationSettings> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) {
        return const NotificationSettings();
      }
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return NotificationSettings.fromMap(Map<String, dynamic>.from(decoded));
      }
      return const NotificationSettings();
    } catch (_) {
      return const NotificationSettings();
    }
  }

  Future<void> save(NotificationSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(settings.toMap()));
  }
}
