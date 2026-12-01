import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:seeweather_flutter/models/city.dart';

typedef CityAssetLoader = Future<String> Function();

class CityRepository {
  CityRepository({CityAssetLoader? loader})
    : _loader =
          loader ??
          (() => rootBundle.loadString('assets/data/china_city.json'));

  final CityAssetLoader _loader;
  Future<List<Province>>? _provinces;

  Future<List<Province>> load() => _provinces ??= _load();

  Future<List<Province>> _load() async {
    final decoded = jsonDecode(await _loader());
    if (decoded is! Map<String, dynamic> || decoded['provinces'] is! List) {
      throw const FormatException('城市数据格式错误');
    }
    return (decoded['provinces'] as List)
        .map((item) => Province.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }
}
