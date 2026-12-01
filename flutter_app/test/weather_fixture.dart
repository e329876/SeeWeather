import 'package:seeweather_flutter/models/weather.dart';

Weather buildWeather({String city = '北京'}) => Weather(
  status: 'ok',
  aqi: const WeatherAqi(
    city: AqiCity(
      aqi: '52',
      co: '1',
      no2: '20',
      o3: '30',
      pm10: '60',
      pm25: '25',
      qlty: '良',
      so2: '8',
    ),
  ),
  basic: WeatherBasic(
    city: city,
    country: '中国',
    id: 'CN101010100',
    latitude: '39.9',
    longitude: '116.4',
    update: const UpdateTime(
      local: '2026-12-01 10:00',
      utc: '2026-12-01 02:00',
    ),
  ),
  now: const NowWeather(
    condition: WeatherCondition(code: '100', text: '晴'),
    feelsLike: '8',
    humidity: '30',
    precipitation: '0',
    pressure: '1020',
    temperature: '10',
    visibility: '16',
    wind: Wind(degree: '20', direction: '北风', scale: '3级', speed: '12'),
  ),
  suggestion: const WeatherSuggestion(
    comfort: SuggestionItem(brief: '较舒适', text: '舒适度建议'),
    carWash: SuggestionItem(brief: '适宜', text: '洗车建议'),
    dress: SuggestionItem(brief: '较冷', text: '穿衣建议'),
    flu: SuggestionItem(brief: '较易发', text: '感冒建议'),
    sport: SuggestionItem(brief: '适宜', text: '运动建议'),
    travel: SuggestionItem(brief: '适宜', text: '旅游建议'),
    uv: SuggestionItem(brief: '弱', text: '紫外线建议'),
  ),
  dailyForecast: [
    DailyForecast(
      astro: const Astro(sunrise: '07:00', sunset: '17:00'),
      condition: const DailyCondition(
        dayCode: '100',
        nightCode: '101',
        dayText: '晴',
        nightText: '多云',
      ),
      date: '2026-12-01',
      humidity: '30',
      precipitation: '0',
      probability: '0',
      pressure: '1020',
      temperature: const Temperature(max: '12', min: '1'),
      visibility: '16',
      wind: const Wind(degree: '20', direction: '北风', scale: '3级', speed: '12'),
    ),
    DailyForecast(
      condition: const DailyCondition(dayText: '多云'),
      date: '2026-12-02',
      temperature: const Temperature(max: '11', min: '0'),
    ),
  ],
  hourlyForecast: const [
    HourlyForecast(
      date: '2026-12-01 11:00',
      humidity: '28',
      probability: '0',
      pressure: '1020',
      temperature: '11',
      wind: Wind(direction: '北风', scale: '3级', speed: '12'),
    ),
  ],
);
