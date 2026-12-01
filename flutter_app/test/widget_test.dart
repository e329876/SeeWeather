import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:seeweather_flutter/controllers/settings_controller.dart';
import 'package:seeweather_flutter/controllers/weather_controller.dart';
import 'package:seeweather_flutter/data/city_repository.dart';
import 'package:seeweather_flutter/data/settings_repository.dart';
import 'package:seeweather_flutter/data/weather_api.dart';
import 'package:seeweather_flutter/data/weather_cache.dart';
import 'package:seeweather_flutter/data/weather_repository.dart';
import 'package:seeweather_flutter/models/weather.dart';
import 'package:seeweather_flutter/pages/city_page.dart';
import 'package:seeweather_flutter/pages/home_page.dart';
import 'package:seeweather_flutter/pages/settings_page.dart';
import 'package:seeweather_flutter/services/notification_service.dart';
import 'package:seeweather_flutter/widgets/weather_cards.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'weather_fixture.dart';

class StubGateway implements WeatherGateway {
  StubGateway({this.error});
  final Object? error;
  int calls = 0;

  @override
  Future<Weather> fetchWeather(String city, {CancelToken? cancelToken}) async {
    calls++;
    if (error != null) throw error!;
    return buildWeather(city: city);
  }
}

class MemoryCache implements WeatherCacheStore {
  CachedWeather? value;

  @override
  Future<CachedWeather?> read(String city, Duration? maxAge) async => value;
  @override
  Future<void> write(String city, Weather weather) async {
    value = CachedWeather(weather: weather, fetchedAt: DateTime.now());
  }

  @override
  Future<void> clear() async => value = null;
}

class FakeNotifications extends NotificationService {
  @override
  Future<void> initialize() async {}
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> showWeather(
    Weather weather,
    String selectedCity, {
    required bool ongoing,
  }) async {}
}

Future<SettingsController> buildSettings() async {
  SharedPreferences.setMockInitialValues({});
  return SettingsController(
    SettingsRepository(await SharedPreferences.getInstance()),
  );
}

Widget appWithWeather(
  SettingsController settings,
  WeatherController controller,
) => MultiProvider(
  providers: [
    ChangeNotifierProvider<SettingsController>.value(value: settings),
    ChangeNotifierProvider<WeatherController>.value(value: controller),
    Provider<NotificationService>(create: (context) => FakeNotifications()),
  ],
  child: const MaterialApp(home: HomePage(autoLoad: false)),
);

void main() {
  testWidgets('four weather cards render with complete data', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: buildWeatherCards(
                buildWeather(),
                0,
                onCurrentTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('current-weather-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('hourly-weather-card')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('suggestion-weather-card')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('forecast-weather-card')), findsOneWidget);
    expect(find.text('北京'), findsNothing);
    expect(find.text('10℃'), findsOneWidget);
    expect(find.text('未来天气'), findsOneWidget);
  });

  testWidgets('missing fields and empty lists stay local', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: buildWeatherCards(
                const Weather(status: 'ok'),
                0,
                onCurrentTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('暂无逐小时预报'), findsOneWidget);
    expect(find.text('暂无未来天气预报'), findsOneWidget);
    expect(find.text('--℃'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('current card opens weather detail dialog', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: buildWeatherCards(
                  buildWeather(),
                  0,
                  onCurrentTap: () =>
                      showWeatherDetails(context, buildWeather(), 0),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('current-weather-card')));
    await tester.pumpAndSettle();
    expect(find.textContaining('能见度'), findsOneWidget);
    expect(find.text('关闭'), findsOneWidget);
  });

  testWidgets('province and city navigation returns selected city', (
    tester,
  ) async {
    final cityJson = File('assets/data/china_city.json').readAsStringSync();
    final repository = CityRepository(loader: () async => cityJson);
    await tester.pumpWidget(
      MaterialApp(home: CityPage(repository: repository)),
    );
    await tester.pumpAndSettle();
    expect(find.text('北京市'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, '北京市'));
    await tester.pumpAndSettle();
    expect(find.text('选择省份'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('选择省份'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, '北京市'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, '北京市'));
    await tester.pumpAndSettle();
    expect(find.byType(CityPage), findsNothing);
  });

  testWidgets('home renders success, cache source, drawer and refresh', (
    tester,
  ) async {
    final settings = await buildSettings();
    final gateway = StubGateway(error: StateError('offline'));
    final cache = MemoryCache()
      ..value = CachedWeather(
        weather: buildWeather(),
        fetchedAt: DateTime(2026, 12, 1, 8),
      );
    final controller = WeatherController(
      WeatherRepository(gateway: gateway, cache: cache),
    );
    await controller.load('北京');
    await tester.pumpWidget(appWithWeather(settings, controller));
    expect(find.text('当前为离线缓存，拉取时间：2026-12-01 08:00'), findsOneWidget);
    expect(find.byKey(const ValueKey('current-weather-card')), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.text('选择城市'), findsOneWidget);
    await tester.tapAt(const Offset(700, 200));
    await tester.pumpAndSettle();

    final refresh = tester.widget<RefreshIndicator>(
      find.byType(RefreshIndicator),
    );
    await refresh.onRefresh();
    await tester.pump();
    expect(gateway.calls, 2);
  });

  testWidgets('home exposes loading and error states', (tester) async {
    final settings = await buildSettings();
    final gateway = StubGateway(error: StateError('offline'));
    final controller = WeatherController(
      WeatherRepository(gateway: gateway, cache: MemoryCache()),
    );
    await controller.load('北京');
    await tester.pumpWidget(appWithWeather(settings, controller));
    expect(find.text('网络连接失败，且该城市没有可用缓存'), findsOneWidget);
    expect(find.text('重新加载'), findsOneWidget);

    final loadingGateway = ControlledGateway();
    final loadingController = WeatherController(
      WeatherRepository(gateway: loadingGateway, cache: MemoryCache()),
    );
    unawaited(loadingController.load('北京'));
    await tester.pumpWidget(appWithWeather(settings, loadingController));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    loadingGateway.completer.complete(buildWeather());
    await tester.pump();
  });

  testWidgets(
    'settings render icon, frequency, notification and cache controls',
    (tester) async {
      final settings = await buildSettings();
      await tester.pumpWidget(
        ChangeNotifierProvider<SettingsController>.value(
          value: settings,
          child: const MaterialApp(home: SettingsPage()),
        ),
      );
      expect(find.text('更换天气图标'), findsOneWidget);
      expect(find.text('自动刷新频率'), findsOneWidget);
      expect(find.text('通知栏常驻'), findsOneWidget);
      expect(find.text('清除天气缓存'), findsOneWidget);
    },
  );
}

class ControlledGateway implements WeatherGateway {
  final completer = Completer<Weather>();

  @override
  Future<Weather> fetchWeather(String city, {CancelToken? cancelToken}) =>
      completer.future;
}
