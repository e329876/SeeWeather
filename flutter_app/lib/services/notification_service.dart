import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:seeweather_flutter/models/weather.dart';

class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _channelId = 'weather_status';
  static const _notificationId = 1;
  static final rootNavigatorKey = GlobalKey<NavigatorState>();
  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@drawable/ic_notification'),
    );
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        rootNavigatorKey.currentState?.popUntil((route) => route.isFirst);
      },
    );
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    await initialize();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? true;
  }

  Future<void> showWeather(
    Weather weather,
    String selectedCity, {
    required bool ongoing,
  }) async {
    await initialize();
    final city = weather.basic?.city ?? selectedCity;
    final condition = weather.now?.condition?.text ?? '天气';
    final temperature = weather.now?.temperature ?? '--';
    await _plugin.show(
      id: _notificationId,
      title: city,
      body: '$condition 当前温度: $temperature℃',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          '天气状态',
          channelDescription: '显示当前城市天气',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: ongoing,
          autoCancel: !ongoing,
          onlyAlertOnce: true,
          icon: '@drawable/ic_notification',
        ),
      ),
      payload: 'weather_home',
    );
  }

  Future<void> cancel() => _plugin.cancel(id: _notificationId);
}
