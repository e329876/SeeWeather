import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:seeweather_flutter/utils/city_name.dart';

class LocationResult {
  const LocationResult({this.city, this.message});

  final String? city;
  final String? message;

  bool get success => city != null && city!.isNotEmpty;
}

class LocationService {
  Future<LocationResult> locateCity() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult(message: '定位服务未开启，已加载当前城市');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationResult(message: '未获得定位权限，已加载当前城市');
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 12),
        ),
      );
      final placemarks = await Geocoding().placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isEmpty) {
        return const LocationResult(message: '无法解析当前位置，已加载当前城市');
      }
      final place = placemarks.first;
      final city = normalizeCityName(
        place.locality?.isNotEmpty == true
            ? place.locality!
            : place.subAdministrativeArea?.isNotEmpty == true
            ? place.subAdministrativeArea!
            : place.administrativeArea ?? '',
      );
      if (city.isEmpty) {
        return const LocationResult(message: '无法识别当前城市，已加载当前城市');
      }
      return LocationResult(city: city);
    } on Object {
      return const LocationResult(message: '定位失败或超时，已加载当前城市');
    }
  }
}
