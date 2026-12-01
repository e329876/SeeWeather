import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:seeweather_flutter/data/city_repository.dart';

void main() {
  test('city asset preserves 34 provinces and 371 cities', () async {
    final repository = CityRepository(
      loader: () => File('assets/data/china_city.json').readAsString(),
    );
    final provinces = await repository.load();
    expect(provinces, hasLength(34));
    expect(provinces.expand((province) => province.cities), hasLength(371));
    expect(provinces.first.name, '北京市');
    expect(provinces.first.cities.single.name, '北京市');
    final guangdong = provinces.singleWhere(
      (province) => province.name == '广东省',
    );
    expect(
      guangdong.cities.map((city) => city.name),
      containsAll(['广州市', '深圳市']),
    );
    expect(identical(repository.load(), repository.load()), isTrue);
  });

  test('invalid city asset fails clearly', () async {
    final repository = CityRepository(loader: () async => '{}');
    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });
}
