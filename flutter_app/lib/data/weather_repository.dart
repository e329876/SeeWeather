import 'package:dio/dio.dart';
import 'package:seeweather_flutter/data/weather_api.dart';
import 'package:seeweather_flutter/data/weather_cache.dart';
import 'package:seeweather_flutter/models/weather.dart';

enum WeatherSource { network, cache }

class WeatherResult {
  const WeatherResult({
    required this.weather,
    required this.source,
    required this.fetchedAt,
  });

  final Weather weather;
  final WeatherSource source;
  final DateTime fetchedAt;

  bool get isCache => source == WeatherSource.cache;
}

class WeatherRepository {
  const WeatherRepository({required this.gateway, required this.cache});

  final WeatherGateway gateway;
  final WeatherCacheStore cache;

  Future<WeatherResult> fetch(
    String city, {
    Duration? cacheMaxAge,
    CancelToken? cancelToken,
  }) async {
    try {
      final weather = await gateway.fetchWeather(
        city,
        cancelToken: cancelToken,
      );
      try {
        await cache.write(city, weather);
      } on Object {
        // A cache write failure must not hide valid network data.
      }
      return WeatherResult(
        weather: weather,
        source: WeatherSource.network,
        fetchedAt: DateTime.now(),
      );
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) rethrow;
      return cacheFallback(city, cacheMaxAge, error);
    } on Object catch (error) {
      return cacheFallback(city, cacheMaxAge, error);
    }
  }

  Future<WeatherResult> cacheFallback(
    String city,
    Duration? cacheMaxAge,
    Object networkError,
  ) async {
    CachedWeather? cached;
    try {
      cached = await cache.read(city, cacheMaxAge);
    } on Object {
      cached = null;
    }
    if (cached != null) {
      return WeatherResult(
        weather: cached.weather,
        source: WeatherSource.cache,
        fetchedAt: cached.fetchedAt,
      );
    }
    if (networkError is WeatherException) throw networkError;
    throw WeatherException('网络连接失败，且该城市没有可用缓存', networkError);
  }
}
