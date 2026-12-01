import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:seeweather_flutter/config/api_config.dart';

class UpdateException implements Exception {
  const UpdateException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AppRelease {
  const AppRelease({
    this.name,
    this.version,
    this.changelog,
    this.updatedAt,
    this.versionShort,
    this.build,
    this.installUrl,
    this.directInstallUrl,
    this.updateUrl,
    this.fileSize,
  });

  final String? name;
  final String? version;
  final String? changelog;
  final int? updatedAt;
  final String? versionShort;
  final String? build;
  final String? installUrl;
  final String? directInstallUrl;
  final String? updateUrl;
  final int? fileSize;

  factory AppRelease.fromJson(Map<String, dynamic> json) => AppRelease(
    name: json['name']?.toString(),
    version: json['version']?.toString(),
    changelog: json['changelog']?.toString(),
    updatedAt: int.tryParse(json['updated_at']?.toString() ?? ''),
    versionShort: json['versionShort']?.toString(),
    build: json['build']?.toString(),
    installUrl: json['install_url']?.toString(),
    directInstallUrl: json['direct_install_url']?.toString(),
    updateUrl: json['update_url']?.toString(),
    fileSize: int.tryParse(
      (json['binary'] as Map?)?['fsize']?.toString() ?? '',
    ),
  );

  String get displayVersion => versionShort ?? version ?? '';
  String? get downloadUrl {
    final url = updateUrl ?? installUrl ?? directInstallUrl;
    return url == null || url.isEmpty ? null : url;
  }
}

int compareVersions(String left, String right) {
  final leftParts = left.split('.');
  final rightParts = right.split('.');
  final length = leftParts.length > rightParts.length
      ? leftParts.length
      : rightParts.length;
  for (var index = 0; index < length; index++) {
    final leftPart = index < leftParts.length
        ? int.tryParse(leftParts[index]) ?? 0
        : 0;
    final rightPart = index < rightParts.length
        ? int.tryParse(rightParts[index]) ?? 0
        : 0;
    if (leftPart != rightPart) return leftPart.compareTo(rightPart);
  }
  return 0;
}

class UpdateService {
  UpdateService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

  final Dio _dio;

  Future<AppRelease> checkLatest() async {
    if (!ApiConfig.hasUpdateConfig) {
      throw const UpdateException('尚未配置更新服务，暂时无法检查更新');
    }
    try {
      final uri = Uri.parse(ApiConfig.firLatestUrl)
          .replace(queryParameters: {'api_token': ApiConfig.firApiToken});
      final response = await _dio.getUri<dynamic>(uri);
      dynamic data = response.data;
      if (data is String) data = jsonDecode(data);
      if (data is! Map) throw const FormatException();
      final release = AppRelease.fromJson(
        data.map((key, value) => MapEntry(key.toString(), value)),
      );
      if (release.displayVersion.isEmpty) throw const FormatException();
      return release;
    } on Object catch (error) {
      if (error is UpdateException) rethrow;
      throw const UpdateException('更新服务暂时不可用，请稍后重试');
    }
  }
}
