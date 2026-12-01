import 'dart:convert';

import 'package:seeweather_flutter/models/weather.dart';
import 'package:seeweather_flutter/utils/city_name.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CachedWeather {
  const CachedWeather({required this.weather, required this.fetchedAt});

  final Weather weather;
  final DateTime fetchedAt;
}

abstract interface class WeatherCacheStore {
  Future<CachedWeather?> read(String city, Duration? maxAge);
  Future<void> write(String city, Weather weather);
  Future<void> clear();
}

class WeatherCache implements WeatherCacheStore {
  WeatherCache(this._preferences);

  static const _prefix = 'weather_cache_v1:';
  final SharedPreferences _preferences;

  String _key(String city) => '$_prefix${normalizeCityName(city)}';

  @override
  Future<CachedWeather?> read(String city, Duration? maxAge) async {
    final raw = _preferences.getString(_key(city));
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) throw const FormatException();
      final fetchedAt = DateTime.parse(decoded['fetchedAt'] as String);
      final weather = Weather.fromJson(
        decoded['weather'] as Map<String, dynamic>,
      );
      if (weather.status != 'ok') throw const FormatException();
      if (maxAge != null && DateTime.now().difference(fetchedAt) > maxAge) {
        return null;
      }
      return CachedWeather(weather: weather, fetchedAt: fetchedAt);
    } on Object {
      await _preferences.remove(_key(city));
      return null;
    }
  }

  @override
  Future<void> write(String city, Weather weather) async {
    final value = jsonEncode({
      'fetchedAt': DateTime.now().toIso8601String(),
      'weather': weather.toJson(),
    });
    if (!await _preferences.setString(_key(city), value)) {
      throw StateError('天气缓存写入失败');
    }
  }

  @override
  Future<void> clear() async {
    final keys = _preferences.getKeys().where((key) => key.startsWith(_prefix));
    for (final key in keys) {
      await _preferences.remove(key);
    }
  }
}
