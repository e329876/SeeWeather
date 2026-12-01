import 'package:flutter/widgets.dart';
import 'package:seeweather_flutter/app.dart';
import 'package:seeweather_flutter/services/background_tasks.dart';
import 'package:seeweather_flutter/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final notifications = NotificationService();
  try {
    await notifications.initialize();
    await BackgroundTasks.initialize();
  } on Object {
    // Platform capability failures are handled where the feature is used.
  }
  runApp(
    SeeWeatherApp(preferences: preferences, notificationService: notifications),
  );
}
