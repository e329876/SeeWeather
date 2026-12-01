import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:seeweather_flutter/config/api_config.dart';
import 'package:seeweather_flutter/models/weather.dart';
import 'package:seeweather_flutter/utils/city_name.dart';

class WeatherException implements Exception {
  const WeatherException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

abstract interface class WeatherGateway {
  Future<Weather> fetchWeather(String city, {CancelToken? cancelToken});
}

Weather parseWeatherResponse(dynamic decoded) {
  if (decoded is String) {
    try {
      decoded = jsonDecode(decoded);
    } on FormatException catch (error) {
      throw WeatherException('天气服务返回了无法识别的数据', error);
    }
  }
  if (decoded is! Map) {
    throw const WeatherException('天气服务返回了无法识别的数据');
  }
  final root = decoded.map((key, value) => MapEntry(key.toString(), value));
  final items = root['HeWeather data service 3.0'];
  if (items is! List || items.isEmpty || items.first is! Map) {
    throw const WeatherException('天气服务未返回有效天气数据');
  }
  final payload = (items.first as Map).map(
    (key, value) => MapEntry(key.toString(), value),
  );
  final weather = Weather.fromJson(payload);
  if (weather.status != 'ok') {
    throw WeatherException(
      '天气服务暂不可用（${weather.status.isEmpty ? '未知状态' : weather.status}）',
    );
  }
  return weather;
}

class WeatherApi implements WeatherGateway {
  WeatherApi({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 12),
              sendTimeout: const Duration(seconds: 12),
            ),
          );

  final Dio _dio;

  @override
  Future<Weather> fetchWeather(String city, {CancelToken? cancelToken}) async {
    if (!ApiConfig.hasWeatherKey) {
      throw const WeatherException(
        '尚未配置和风 API Key，请通过 --dart-define-from-file 注入私有配置',
      );
    }
    final normalizedCity = normalizeCityName(city);
    if (normalizedCity.isEmpty) {
      throw const WeatherException('城市名称不能为空');
    }
    final host = ApiConfig.weatherHost.endsWith('/')
        ? ApiConfig.weatherHost
        : '${ApiConfig.weatherHost}/';
    final uri = Uri.parse(host)
        .resolve('weather')
        .replace(
          queryParameters: {
            'city': normalizedCity,
            'key': ApiConfig.weatherKey,
          },
        );

    final response = await _dio.getUri<dynamic>(uri, cancelToken: cancelToken);
    return parseWeatherResponse(response.data);
  }
}
