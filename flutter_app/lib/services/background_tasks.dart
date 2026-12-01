import 'package:flutter/widgets.dart';
import 'package:seeweather_flutter/data/settings_repository.dart';
import 'package:seeweather_flutter/data/weather_api.dart';
import 'package:seeweather_flutter/data/weather_cache.dart';
import 'package:seeweather_flutter/data/weather_repository.dart';
import 'package:seeweather_flutter/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

abstract final class BackgroundTasks {
  static const uniqueName = 'seeweather-periodic-update';
  static const taskName = 'refresh-weather';

  static Future<void> initialize() =>
      Workmanager().initialize(backgroundCallback);

  static Future<void> configure(int hours) async {
    if (hours == 0) {
      await Workmanager().cancelByUniqueName(uniqueName);
      return;
    }
    await Workmanager().registerPeriodicTask(
      uniqueName,
      taskName,
      frequency: Duration(hours: hours),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
  }
}

@pragma('vm:entry-point')
void backgroundCallback() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      final preferences = await SharedPreferences.getInstance();
      final settings = SettingsRepository(preferences);
      final cache = WeatherCache(preferences);
      final repository = WeatherRepository(gateway: WeatherApi(), cache: cache);
      final result = await repository.fetch(
        settings.cityName,
        cacheMaxAge: settings.autoUpdateHours == 0
            ? null
            : Duration(hours: settings.autoUpdateHours),
      );
      if (result.source == WeatherSource.network) {
        await NotificationService().showWeather(
          result.weather,
          settings.cityName,
          ongoing: settings.notificationOngoing,
        );
      }
      return true;
    } on Object {
      return false;
    }
  });
}
