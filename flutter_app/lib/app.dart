import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:seeweather_flutter/controllers/settings_controller.dart';
import 'package:seeweather_flutter/controllers/weather_controller.dart';
import 'package:seeweather_flutter/data/city_repository.dart';
import 'package:seeweather_flutter/data/settings_repository.dart';
import 'package:seeweather_flutter/data/weather_api.dart';
import 'package:seeweather_flutter/data/weather_cache.dart';
import 'package:seeweather_flutter/data/weather_repository.dart';
import 'package:seeweather_flutter/pages/splash_page.dart';
import 'package:seeweather_flutter/services/location_service.dart';
import 'package:seeweather_flutter/services/notification_service.dart';
import 'package:seeweather_flutter/services/update_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SeeWeatherApp extends StatelessWidget {
  const SeeWeatherApp({
    super.key,
    required this.preferences,
    required this.notificationService,
  });

  final SharedPreferences preferences;
  final NotificationService notificationService;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider(create: (context) => SettingsRepository(preferences)),
      ChangeNotifierProvider(
        create: (context) => SettingsController(context.read()),
      ),
      Provider<WeatherGateway>(create: (context) => WeatherApi()),
      Provider(create: (context) => WeatherCache(preferences)),
      Provider(
        create: (context) => WeatherRepository(
          gateway: context.read(),
          cache: context.read<WeatherCache>(),
        ),
      ),
      ChangeNotifierProvider(
        create: (context) => WeatherController(context.read()),
      ),
      Provider(create: (context) => CityRepository()),
      Provider(create: (context) => LocationService()),
      Provider.value(value: notificationService),
      Provider(create: (context) => UpdateService()),
    ],
    child: MaterialApp(
      navigatorKey: NotificationService.rootNavigatorKey,
      title: '就看天气',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff358dcc)),
        scaffoldBackgroundColor: const Color(0xfff4f6f8),
      ),
      home: const SplashPage(),
    ),
  );
}
