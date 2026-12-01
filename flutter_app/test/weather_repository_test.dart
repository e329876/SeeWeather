import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seeweather_flutter/data/weather_api.dart';
import 'package:seeweather_flutter/data/weather_cache.dart';
import 'package:seeweather_flutter/data/weather_repository.dart';
import 'package:seeweather_flutter/models/weather.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'weather_fixture.dart';

class FakeGateway implements WeatherGateway {
  FakeGateway(this.handler);

  final Future<Weather> Function(String city) handler;

  @override
  Future<Weather> fetchWeather(String city, {CancelToken? cancelToken}) =>
      handler(city);
}

class FakeCache implements WeatherCacheStore {
  CachedWeather? value;
  Duration? requestedMaxAge;
  bool failRead = false;
  bool failWrite = false;
  int writes = 0;

  @override
  Future<CachedWeather?> read(String city, Duration? maxAge) async {
    if (failRead) throw StateError('read failed');
    requestedMaxAge = maxAge;
    return value;
  }

  @override
  Future<void> write(String city, Weather weather) async {
    if (failWrite) throw StateError('write failed');
    writes++;
    value = CachedWeather(weather: weather, fetchedAt: DateTime.now());
  }

  @override
  Future<void> clear() async => value = null;
}

void main() {
  group('WeatherRepository', () {
    test('returns network data and writes a city cache', () async {
      final cache = FakeCache();
      final repository = WeatherRepository(
        gateway: FakeGateway((city) async => buildWeather(city: city)),
        cache: cache,
      );
      final result = await repository.fetch('北京市');
      expect(result.source, WeatherSource.network);
      expect(result.weather.basic?.city, '北京市');
      expect(cache.writes, 1);
    });

    test('cache write failure does not hide network data', () async {
      final cache = FakeCache()..failWrite = true;
      final repository = WeatherRepository(
        gateway: FakeGateway((city) async => buildWeather()),
        cache: cache,
      );
      final result = await repository.fetch('北京');
      expect(result.source, WeatherSource.network);
      expect(result.weather.status, 'ok');
    });

    test('network failure falls back to a valid cache', () async {
      final fetchedAt = DateTime(2026, 12, 1, 8);
      final cache = FakeCache()
        ..value = CachedWeather(weather: buildWeather(), fetchedAt: fetchedAt);
      final repository = WeatherRepository(
        gateway: FakeGateway(
          (city) async => throw DioException(
            requestOptions: RequestOptions(),
            type: DioExceptionType.connectionTimeout,
          ),
        ),
        cache: cache,
      );
      final result = await repository.fetch(
        '北京',
        cacheMaxAge: const Duration(hours: 3),
      );
      expect(result.source, WeatherSource.cache);
      expect(result.fetchedAt, fetchedAt);
      expect(cache.requestedMaxAge, const Duration(hours: 3));
    });

    test('network and cache read failure produce a clear error', () async {
      final cache = FakeCache()..failRead = true;
      final repository = WeatherRepository(
        gateway: FakeGateway((city) async => throw StateError('offline')),
        cache: cache,
      );
      await expectLater(
        repository.fetch('北京'),
        throwsA(isA<WeatherException>()),
      );
    });

    test('configuration error is retained when no cache exists', () async {
      final repository = WeatherRepository(
        gateway: FakeGateway(
          (city) async => throw const WeatherException('缺少 API Key'),
        ),
        cache: FakeCache(),
      );
      await expectLater(
        repository.fetch('北京'),
        throwsA(
          isA<WeatherException>().having(
            (error) => error.message,
            'message',
            contains('API Key'),
          ),
        ),
      );
    });
  });

  group('WeatherCache', () {
    test('round trips, rejects expired and removes corrupted data', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final cache = WeatherCache(preferences);
      await cache.write('北京市', buildWeather());
      final cached = await cache.read('北京', const Duration(hours: 3));
      expect(cached?.weather.basic?.city, '北京');

      await preferences.setString(
        'weather_cache_v1:北京',
        jsonEncode({
          'fetchedAt': '2020-01-01T00:00:00.000',
          'weather': buildWeather().toJson(),
        }),
      );
      expect(await cache.read('北京', const Duration(hours: 3)), isNull);
      expect(await cache.read('北京', null), isNotNull);

      await preferences.setString('weather_cache_v1:北京', 'not-json');
      expect(await cache.read('北京', null), isNull);
      expect(preferences.getString('weather_cache_v1:北京'), isNull);
    });
  });
}
