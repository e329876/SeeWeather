import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seeweather_flutter/controllers/weather_controller.dart';
import 'package:seeweather_flutter/data/weather_api.dart';
import 'package:seeweather_flutter/data/weather_cache.dart';
import 'package:seeweather_flutter/data/weather_repository.dart';
import 'package:seeweather_flutter/models/weather.dart';

import 'weather_fixture.dart';

class ControlledGateway implements WeatherGateway {
  final requests = <String, Completer<Weather>>{};

  @override
  Future<Weather> fetchWeather(String city, {CancelToken? cancelToken}) {
    return (requests[city] = Completer<Weather>()).future;
  }
}

class NoopCache implements WeatherCacheStore {
  @override
  Future<CachedWeather?> read(String city, Duration? maxAge) async => null;
  @override
  Future<void> write(String city, Weather weather) async {}
  @override
  Future<void> clear() async {}
}

void main() {
  test(
    'late Beijing response cannot overwrite newer Shanghai response',
    () async {
      final gateway = ControlledGateway();
      final controller = WeatherController(
        WeatherRepository(gateway: gateway, cache: NoopCache()),
      );
      final beijing = controller.load('北京');
      expect(controller.isLoading, isTrue);
      final shanghai = controller.load('上海');
      gateway.requests['上海']!.complete(buildWeather(city: '上海'));
      await shanghai;
      expect(controller.result?.weather.basic?.city, '上海');
      expect(controller.isLoading, isFalse);

      gateway.requests['北京']!.complete(buildWeather(city: '北京'));
      await beijing;
      expect(controller.city, '上海');
      expect(controller.result?.weather.basic?.city, '上海');
      expect(controller.status, WeatherLoadStatus.success);
      controller.dispose();
    },
  );

  test('newest failure alone controls error state', () async {
    final gateway = ControlledGateway();
    final controller = WeatherController(
      WeatherRepository(gateway: gateway, cache: NoopCache()),
    );
    final first = controller.load('北京');
    final second = controller.load('上海');
    gateway.requests['上海']!.completeError(StateError('offline'));
    await second;
    expect(controller.status, WeatherLoadStatus.error);
    gateway.requests['北京']!.complete(buildWeather());
    await first;
    expect(controller.city, '上海');
    expect(controller.status, WeatherLoadStatus.error);
    expect(controller.result, isNull);
    controller.dispose();
  });
}
