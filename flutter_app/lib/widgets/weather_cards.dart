import 'package:material_ui/material_ui.dart';
import 'package:seeweather_flutter/models/weather.dart';
import 'package:seeweather_flutter/utils/city_name.dart';
import 'package:seeweather_flutter/utils/weather_icons.dart';

String _value(String? value) => value == null || value.isEmpty ? '--' : value;

List<Widget> buildWeatherCards(
  Weather weather,
  int iconType, {
  required VoidCallback onCurrentTap,
}) => [
  CurrentWeatherCard(
    key: const ValueKey('current-weather-card'),
    weather: weather,
    iconType: iconType,
    onTap: onCurrentTap,
  ),
  HourlyWeatherCard(
    key: const ValueKey('hourly-weather-card'),
    weather: weather,
  ),
  SuggestionWeatherCard(
    key: const ValueKey('suggestion-weather-card'),
    weather: weather,
  ),
  ForecastWeatherCard(
    key: const ValueKey('forecast-weather-card'),
    weather: weather,
    iconType: iconType,
  ),
];

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    ),
  );
}

class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.weather,
    required this.iconType,
    required this.onTap,
  });

  final Weather weather;
  final int iconType;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final now = weather.now;
    final today = weather.dailyForecast.isEmpty
        ? null
        : weather.dailyForecast.first;
    final air = weather.aqi?.city;
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_value(now?.temperature)}℃',
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                        Text(
                          _value(now?.condition?.text),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                  Image.asset(
                    weatherIconAsset(now?.condition?.text, iconType),
                    width: 76,
                    height: 76,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 20,
                runSpacing: 8,
                children: [
                  Text('最高 ${_value(today?.temperature?.max)}°'),
                  Text('最低 ${_value(today?.temperature?.min)}°'),
                  Text('PM2.5 ${_value(air?.pm25)}'),
                  Text('空气质量 ${_value(air?.qlty)}'),
                ],
              ),
              const Align(
                alignment: Alignment.centerRight,
                child: Text('点击查看详情', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HourlyWeatherCard extends StatelessWidget {
  const HourlyWeatherCard({super.key, required this.weather});

  final Weather weather;

  @override
  Widget build(BuildContext context) => _WeatherCard(
    title: '逐小时预报',
    children: [
      if (weather.hourlyForecast.isEmpty)
        const Text('暂无逐小时预报')
      else
        ...weather.hourlyForecast.map((hour) {
          final date = hour.date;
          final time = date == null
              ? '--'
              : date.length >= 5
              ? date.substring(date.length - 5)
              : date;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                SizedBox(width: 58, child: Text(time)),
                Expanded(child: Text('${_value(hour.temperature)}°')),
                Expanded(child: Text('湿度 ${_value(hour.humidity)}%')),
                Text('${_value(hour.wind?.speed)} km/h'),
              ],
            ),
          );
        }),
    ],
  );
}

class SuggestionWeatherCard extends StatelessWidget {
  const SuggestionWeatherCard({super.key, required this.weather});

  final Weather weather;

  @override
  Widget build(BuildContext context) {
    final suggestion = weather.suggestion;
    return _WeatherCard(
      title: '生活建议',
      children: [
        _SuggestionRow(
          asset: 'assets/images/icon_cloth.png',
          title: '穿衣指数',
          item: suggestion?.dress,
        ),
        _SuggestionRow(
          asset: 'assets/images/icon_sport.png',
          title: '运动指数',
          item: suggestion?.sport,
        ),
        _SuggestionRow(
          asset: 'assets/images/icon_travel.png',
          title: '旅游指数',
          item: suggestion?.travel,
        ),
        _SuggestionRow(
          asset: 'assets/images/icon_flu.png',
          title: '感冒指数',
          item: suggestion?.flu,
        ),
      ],
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({required this.asset, required this.title, this.item});

  final String asset;
  final String title;
  final SuggestionItem? item;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(asset, width: 28, height: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$title · ${_value(item?.brief)}'),
              const SizedBox(height: 4),
              Text(
                _value(item?.text),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class ForecastWeatherCard extends StatelessWidget {
  const ForecastWeatherCard({
    super.key,
    required this.weather,
    required this.iconType,
  });

  final Weather weather;
  final int iconType;

  @override
  Widget build(BuildContext context) => _WeatherCard(
    title: '未来天气',
    children: [
      if (weather.dailyForecast.isEmpty)
        const Text('暂无未来天气预报')
      else
        ...weather.dailyForecast.asMap().entries.map((entry) {
          final index = entry.key;
          final day = entry.value;
          final date = switch (index) {
            0 => '今日',
            1 => '明日',
            _ => dayForWeek(day.date),
          };
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                Row(
                  children: [
                    SizedBox(width: 64, child: Text(date)),
                    Image.asset(
                      weatherIconAsset(day.condition?.dayText, iconType),
                      width: 32,
                      height: 32,
                    ),
                    const SizedBox(width: 10),
                    Text(_value(day.condition?.dayText)),
                    const Spacer(),
                    Text(
                      '${_value(day.temperature?.min)}° / ${_value(day.temperature?.max)}°',
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${_value(day.wind?.scale)} ${_value(day.wind?.direction)}，'
                    '风速 ${_value(day.wind?.speed)} km/h，'
                    '降水几率 ${_value(day.probability)}%',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          );
        }),
    ],
  );
}

Future<void> showWeatherDetails(
  BuildContext context,
  Weather weather,
  int iconType,
) {
  final now = weather.now;
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(weatherDialogBackground(now?.condition?.code)),
            fit: BoxFit.cover,
          ),
        ),
        child: ColoredBox(
          color: Colors.black45,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _value(weather.basic?.city),
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 12),
                Image.asset(
                  weatherIconAsset(now?.condition?.text, iconType),
                  width: 64,
                  height: 64,
                ),
                Text(
                  '${_value(now?.temperature)}° · ${_value(now?.condition?.text)}',
                  style: const TextStyle(color: Colors.white, fontSize: 22),
                ),
                const SizedBox(height: 16),
                Text(
                  '体感 ${_value(now?.feelsLike)}℃  ·  湿度 ${_value(now?.humidity)}%\n'
                  '${_value(now?.wind?.direction)} ${_value(now?.wind?.scale)}\n'
                  '能见度 ${_value(now?.visibility)} km  ·  气压 ${_value(now?.pressure)} hPa',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, height: 1.8),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    '关闭',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
