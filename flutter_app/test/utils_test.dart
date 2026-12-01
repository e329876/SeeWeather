import 'package:flutter_test/flutter_test.dart';
import 'package:seeweather_flutter/services/update_service.dart';
import 'package:seeweather_flutter/utils/city_name.dart';
import 'package:seeweather_flutter/utils/weather_icons.dart';

void main() {
  test('city suffix cleanup follows the original rules', () {
    expect(normalizeCityName(' 北京市 '), '北京');
    expect(normalizeCityName('广西壮族自治区'), '广西壮族');
    expect(normalizeCityName('香港特别行政区'), '香港');
    expect(normalizeCityName('阿里地区'), '阿里');
  });

  test('date and icon helpers handle valid and unknown values', () {
    expect(dayForWeek('2026-12-01'), '星期二');
    expect(dayForWeek('bad'), 'bad');
    expect(weatherIconAsset('晴', 0), endsWith('type_one_sunny.png'));
    expect(weatherIconAsset('晴', 1), endsWith('type_two_sunny.png'));
    expect(weatherIconAsset('未知天气', 0), endsWith('none.png'));
    expect(weatherDialogBackground('100'), endsWith('dialog_bg_sunny.png'));
    expect(weatherDialogBackground('300'), endsWith('dialog_bg_rainy.png'));
    expect(weatherDialogBackground(null), endsWith('dialog_bg_cloudy.png'));
  });

  test('versions compare numerically rather than lexicographically', () {
    expect(compareVersions('1.10.0', '1.9.9'), greaterThan(0));
    expect(compareVersions('1.0', '1.0.0'), 0);
    expect(compareVersions('2.0.0', '10.0.0'), lessThan(0));
  });

  test('release model reads Fir fields and download fallbacks', () {
    final release = AppRelease.fromJson({
      'name': '就看天气',
      'versionShort': '1.1.0',
      'version': '2',
      'updated_at': '123',
      'install_url': 'https://example.com/install',
      'binary': {'fsize': '1024'},
    });
    expect(release.displayVersion, '1.1.0');
    expect(release.updatedAt, 123);
    expect(release.fileSize, 1024);
    expect(release.downloadUrl, 'https://example.com/install');
  });
}
