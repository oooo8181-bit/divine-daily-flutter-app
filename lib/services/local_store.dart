import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/daily_blessing.dart';

class LocalStore {
  static const _selectedGodKey = 'selected_god_id';
  static const _notificationsKey = 'notifications_enabled';

  static String _blessingKey(String godId) => 'daily_blessing_$godId';

  Future<String?> getSelectedGodId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedGodKey);
  }

  Future<void> saveSelectedGodId(String godId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedGodKey, godId);
  }

  Future<bool> getNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsKey) ?? false;
  }

  Future<void> saveNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, enabled);
  }

  Future<DailyBlessing?> getCachedBlessing(String godId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_blessingKey(godId));
    if (raw == null) return null;
    try {
      return DailyBlessing.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveBlessing(String godId, DailyBlessing blessing) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_blessingKey(godId), jsonEncode(blessing.toJson()));
  }
}
