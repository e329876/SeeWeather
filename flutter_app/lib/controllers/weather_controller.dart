import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:seeweather_flutter/data/weather_repository.dart';

enum WeatherLoadStatus { idle, loading, success, error }

class WeatherController extends ChangeNotifier {
  WeatherController(this._repository);

  final WeatherRepository _repository;
  int _requestId = 0;
  CancelToken? _cancelToken;
  WeatherLoadStatus _status = WeatherLoadStatus.idle;
  WeatherResult? _result;
  Object? _error;
  String _city = '';

  WeatherLoadStatus get status => _status;
  WeatherResult? get result => _result;
  Object? get error => _error;
  String get city => _city;
  bool get isLoading => _status == WeatherLoadStatus.loading;

  Future<void> load(String city, {Duration? cacheMaxAge}) async {
    final id = ++_requestId;
    _cancelToken?.cancel();
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;
    _city = city;
    _status = WeatherLoadStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.fetch(
        city,
        cacheMaxAge: cacheMaxAge,
        cancelToken: cancelToken,
      );
      if (id != _requestId || city != _city) return;
      _result = result;
      _status = WeatherLoadStatus.success;
      notifyListeners();
    } on Object catch (error) {
      if (id != _requestId || city != _city || cancelToken.isCancelled) return;
      _error = error;
      _status = WeatherLoadStatus.error;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _requestId++;
    _cancelToken?.cancel();
    super.dispose();
  }
}
