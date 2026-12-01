import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  const SettingsRepository(this._preferences);

  static const _cityKey = '城市';
  static const _iconKey = 'change_icons';
  static const _autoUpdateKey = 'change_update_time';
  static const _notificationKey = 'notification_model';

  final SharedPreferences _preferences;

  String get cityName => _preferences.getString(_cityKey) ?? '北京';
  int get iconType => _preferences.getInt(_iconKey) == 1 ? 1 : 0;
  int get autoUpdateHours {
    final value = _preferences.getInt(_autoUpdateKey) ?? 3;
    return value.clamp(0, 24);
  }

  bool get notificationOngoing =>
      _preferences.getBool(_notificationKey) ?? true;

  Future<void> setCityName(String value) async {
    await _preferences.setString(_cityKey, value);
  }

  Future<void> setIconType(int value) async {
    await _preferences.setInt(_iconKey, value == 1 ? 1 : 0);
  }

  Future<void> setAutoUpdateHours(int value) async {
    await _preferences.setInt(_autoUpdateKey, value.clamp(0, 24));
  }

  Future<void> setNotificationOngoing(bool value) async {
    await _preferences.setBool(_notificationKey, value);
  }
}
