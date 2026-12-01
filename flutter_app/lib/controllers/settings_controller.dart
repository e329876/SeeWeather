import 'package:flutter/foundation.dart';
import 'package:seeweather_flutter/data/settings_repository.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._repository);

  final SettingsRepository _repository;

  String get cityName => _repository.cityName;
  int get iconType => _repository.iconType;
  int get autoUpdateHours => _repository.autoUpdateHours;
  bool get notificationOngoing => _repository.notificationOngoing;
  Duration? get cacheMaxAge =>
      autoUpdateHours == 0 ? null : Duration(hours: autoUpdateHours);

  Future<void> setCityName(String value) async {
    await _repository.setCityName(value);
    notifyListeners();
  }

  Future<void> setIconType(int value) async {
    await _repository.setIconType(value);
    notifyListeners();
  }

  Future<void> setAutoUpdateHours(int value) async {
    await _repository.setAutoUpdateHours(value);
    notifyListeners();
  }

  Future<void> setNotificationOngoing(bool value) async {
    await _repository.setNotificationOngoing(value);
    notifyListeners();
  }
}
