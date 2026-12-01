abstract final class ApiConfig {
  static const weatherHost = String.fromEnvironment(
    'HEWEATHER_API_HOST',
    defaultValue: 'https://api.heweather.com/x3/',
  );
  static const weatherKey = String.fromEnvironment('HEWEATHER_API_KEY');
  static const firLatestUrl = String.fromEnvironment(
    'FIR_LATEST_URL',
    defaultValue: 'https://api.fir.im/apps/latest/5630e5f1f2fc425c52000006',
  );
  static const firApiToken = String.fromEnvironment('FIR_API_TOKEN');

  static bool get hasWeatherKey => weatherKey.trim().isNotEmpty;
  static bool get hasUpdateConfig =>
      firLatestUrl.trim().isNotEmpty && firApiToken.trim().isNotEmpty;
}
