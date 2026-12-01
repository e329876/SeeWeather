import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:seeweather_flutter/config/api_config.dart';
import 'package:seeweather_flutter/data/weather_api.dart';
import 'package:seeweather_flutter/models/weather.dart';

import 'weather_fixture.dart';

void main() {
  group('Weather model', () {
    test('parses and serializes the complete legacy response', () {
      final response = {
        'HeWeather data service 3.0': [buildWeather(city: '上海').toJson()],
      };
      final weather = parseWeatherResponse(response);
      expect(weather.basic?.city, '上海');
      expect(weather.aqi?.city?.pm25, '25');
      expect(weather.now?.wind?.direction, '北风');
      expect(weather.suggestion?.uv?.text, '紫外线建议');
      expect(
        weather.dailyForecast
            .singleWhere((day) => day.date == '2026-12-01')
            .astro
            ?.sunrise,
        '07:00',
      );
      expect(weather.hourlyForecast.single.wind?.speed, '12');
      expect(Weather.fromJson(weather.toJson()).basic?.city, '上海');
      expect(jsonDecode(jsonEncode(weather.toJson()))['now']['tmp'], '10');
    });

    test('tolerates missing, null and numeric fields', () {
      final weather = Weather.fromJson({
        'status': null,
        'basic': {'city': null, 'cnty': '中国'},
        'now': {'tmp': 8, 'cond': null},
        'aqi': null,
        'daily_forecast': null,
        'hourly_forecast': [
          null,
          {'tmp': 9},
        ],
      });
      expect(weather.status, isEmpty);
      expect(weather.basic?.city, isNull);
      expect(weather.now?.temperature, '8');
      expect(weather.now?.condition, isNull);
      expect(weather.aqi, isNull);
      expect(weather.dailyForecast, isEmpty);
      expect(weather.hourlyForecast.single.temperature, '9');
    });

    test('handles empty forecast arrays without accessing first', () {
      final weather = Weather.fromJson(const {'status': 'ok'});
      expect(weather.dailyForecast, isEmpty);
      expect(weather.hourlyForecast, isEmpty);
    });
  });

  test('missing API key fails before any network request', () async {
    if (ApiConfig.hasWeatherKey) return;
    await expectLater(
      WeatherApi().fetchWeather('北京'),
      throwsA(
        isA<WeatherException>().having(
          (error) => error.message,
          'message',
          contains('尚未配置和风 API Key'),
        ),
      ),
    );
  });

  group('Legacy response validation', () {
    test('rejects non-ok status', () {
      expect(
        () => parseWeatherResponse({
          'HeWeather data service 3.0': [
            {'status': 'invalid key'},
          ],
        }),
        throwsA(isA<WeatherException>()),
      );
    });

    test('rejects malformed JSON and missing payload', () {
      expect(
        () => parseWeatherResponse('{bad'),
        throwsA(isA<WeatherException>()),
      );
      expect(() => parseWeatherResponse({}), throwsA(isA<WeatherException>()));
      expect(
        () => parseWeatherResponse({'HeWeather data service 3.0': []}),
        throwsA(isA<WeatherException>()),
      );
    });
  });
}
