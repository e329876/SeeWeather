typedef JsonMap = Map<String, dynamic>;

JsonMap? _asMap(dynamic value) {
  if (value is JsonMap) return value;
  if (value is Map) {
    return value.map((key, value) => MapEntry(key.toString(), value));
  }
  return null;
}

List<JsonMap> _asMaps(dynamic value) {
  if (value is! List) return const [];
  return value.map(_asMap).whereType<JsonMap>().toList(growable: false);
}

String? _text(dynamic value) {
  if (value == null) return null;
  return value is String ? value : value.toString();
}

class Weather {
  const Weather({
    this.aqi,
    this.basic,
    this.now,
    this.status = '',
    this.suggestion,
    this.dailyForecast = const [],
    this.hourlyForecast = const [],
  });

  final WeatherAqi? aqi;
  final WeatherBasic? basic;
  final NowWeather? now;
  final String status;
  final WeatherSuggestion? suggestion;
  final List<DailyForecast> dailyForecast;
  final List<HourlyForecast> hourlyForecast;

  factory Weather.fromJson(JsonMap json) => Weather(
    aqi: _asMap(json['aqi']) == null
        ? null
        : WeatherAqi.fromJson(_asMap(json['aqi'])!),
    basic: _asMap(json['basic']) == null
        ? null
        : WeatherBasic.fromJson(_asMap(json['basic'])!),
    now: _asMap(json['now']) == null
        ? null
        : NowWeather.fromJson(_asMap(json['now'])!),
    status: _text(json['status']) ?? '',
    suggestion: _asMap(json['suggestion']) == null
        ? null
        : WeatherSuggestion.fromJson(_asMap(json['suggestion'])!),
    dailyForecast: _asMaps(json['daily_forecast'])
        .map(DailyForecast.fromJson)
        .toList(growable: false),
    hourlyForecast: _asMaps(json['hourly_forecast'])
        .map(HourlyForecast.fromJson)
        .toList(growable: false),
  );

  JsonMap toJson() => {
    'aqi': aqi?.toJson(),
    'basic': basic?.toJson(),
    'now': now?.toJson(),
    'status': status,
    'suggestion': suggestion?.toJson(),
    'daily_forecast': dailyForecast.map((item) => item.toJson()).toList(),
    'hourly_forecast': hourlyForecast.map((item) => item.toJson()).toList(),
  };
}

class WeatherAqi {
  const WeatherAqi({this.city});

  final AqiCity? city;

  factory WeatherAqi.fromJson(JsonMap json) => WeatherAqi(
    city: _asMap(json['city']) == null
        ? null
        : AqiCity.fromJson(_asMap(json['city'])!),
  );

  JsonMap toJson() => {'city': city?.toJson()};
}

class AqiCity {
  const AqiCity({
    this.aqi,
    this.co,
    this.no2,
    this.o3,
    this.pm10,
    this.pm25,
    this.qlty,
    this.so2,
  });

  final String? aqi;
  final String? co;
  final String? no2;
  final String? o3;
  final String? pm10;
  final String? pm25;
  final String? qlty;
  final String? so2;

  factory AqiCity.fromJson(JsonMap json) => AqiCity(
    aqi: _text(json['aqi']),
    co: _text(json['co']),
    no2: _text(json['no2']),
    o3: _text(json['o3']),
    pm10: _text(json['pm10']),
    pm25: _text(json['pm25']),
    qlty: _text(json['qlty']),
    so2: _text(json['so2']),
  );

  JsonMap toJson() => {
    'aqi': aqi,
    'co': co,
    'no2': no2,
    'o3': o3,
    'pm10': pm10,
    'pm25': pm25,
    'qlty': qlty,
    'so2': so2,
  };
}

class WeatherBasic {
  const WeatherBasic({
    this.city,
    this.country,
    this.id,
    this.latitude,
    this.longitude,
    this.update,
  });

  final String? city;
  final String? country;
  final String? id;
  final String? latitude;
  final String? longitude;
  final UpdateTime? update;

  factory WeatherBasic.fromJson(JsonMap json) => WeatherBasic(
    city: _text(json['city']),
    country: _text(json['cnty']),
    id: _text(json['id']),
    latitude: _text(json['lat']),
    longitude: _text(json['lon']),
    update: _asMap(json['update']) == null
        ? null
        : UpdateTime.fromJson(_asMap(json['update'])!),
  );

  JsonMap toJson() => {
    'city': city,
    'cnty': country,
    'id': id,
    'lat': latitude,
    'lon': longitude,
    'update': update?.toJson(),
  };
}

class UpdateTime {
  const UpdateTime({this.local, this.utc});

  final String? local;
  final String? utc;

  factory UpdateTime.fromJson(JsonMap json) =>
      UpdateTime(local: _text(json['loc']), utc: _text(json['utc']));

  JsonMap toJson() => {'loc': local, 'utc': utc};
}

class NowWeather {
  const NowWeather({
    this.condition,
    this.feelsLike,
    this.humidity,
    this.precipitation,
    this.pressure,
    this.temperature,
    this.visibility,
    this.wind,
  });

  final WeatherCondition? condition;
  final String? feelsLike;
  final String? humidity;
  final String? precipitation;
  final String? pressure;
  final String? temperature;
  final String? visibility;
  final Wind? wind;

  factory NowWeather.fromJson(JsonMap json) => NowWeather(
    condition: _asMap(json['cond']) == null
        ? null
        : WeatherCondition.fromJson(_asMap(json['cond'])!),
    feelsLike: _text(json['fl']),
    humidity: _text(json['hum']),
    precipitation: _text(json['pcpn']),
    pressure: _text(json['pres']),
    temperature: _text(json['tmp']),
    visibility: _text(json['vis']),
    wind: _asMap(json['wind']) == null
        ? null
        : Wind.fromJson(_asMap(json['wind'])!),
  );

  JsonMap toJson() => {
    'cond': condition?.toJson(),
    'fl': feelsLike,
    'hum': humidity,
    'pcpn': precipitation,
    'pres': pressure,
    'tmp': temperature,
    'vis': visibility,
    'wind': wind?.toJson(),
  };
}

class WeatherCondition {
  const WeatherCondition({this.code, this.text});

  final String? code;
  final String? text;

  factory WeatherCondition.fromJson(JsonMap json) =>
      WeatherCondition(code: _text(json['code']), text: _text(json['txt']));

  JsonMap toJson() => {'code': code, 'txt': text};
}

class Wind {
  const Wind({this.degree, this.direction, this.scale, this.speed});

  final String? degree;
  final String? direction;
  final String? scale;
  final String? speed;

  factory Wind.fromJson(JsonMap json) => Wind(
    degree: _text(json['deg']),
    direction: _text(json['dir']),
    scale: _text(json['sc']),
    speed: _text(json['spd']),
  );

  JsonMap toJson() => {
    'deg': degree,
    'dir': direction,
    'sc': scale,
    'spd': speed,
  };
}

class WeatherSuggestion {
  const WeatherSuggestion({
    this.comfort,
    this.carWash,
    this.dress,
    this.flu,
    this.sport,
    this.travel,
    this.uv,
  });

  final SuggestionItem? comfort;
  final SuggestionItem? carWash;
  final SuggestionItem? dress;
  final SuggestionItem? flu;
  final SuggestionItem? sport;
  final SuggestionItem? travel;
  final SuggestionItem? uv;

  factory WeatherSuggestion.fromJson(JsonMap json) => WeatherSuggestion(
    comfort: _item(json['comf']),
    carWash: _item(json['cw']),
    dress: _item(json['drsg']),
    flu: _item(json['flu']),
    sport: _item(json['sport']),
    travel: _item(json['trav']),
    uv: _item(json['uv']),
  );

  static SuggestionItem? _item(dynamic value) {
    final map = _asMap(value);
    return map == null ? null : SuggestionItem.fromJson(map);
  }

  JsonMap toJson() => {
    'comf': comfort?.toJson(),
    'cw': carWash?.toJson(),
    'drsg': dress?.toJson(),
    'flu': flu?.toJson(),
    'sport': sport?.toJson(),
    'trav': travel?.toJson(),
    'uv': uv?.toJson(),
  };
}

class SuggestionItem {
  const SuggestionItem({this.brief, this.text});

  final String? brief;
  final String? text;

  factory SuggestionItem.fromJson(JsonMap json) =>
      SuggestionItem(brief: _text(json['brf']), text: _text(json['txt']));

  JsonMap toJson() => {'brf': brief, 'txt': text};
}

class DailyForecast {
  const DailyForecast({
    this.astro,
    this.condition,
    this.date,
    this.humidity,
    this.precipitation,
    this.probability,
    this.pressure,
    this.temperature,
    this.visibility,
    this.wind,
  });

  final Astro? astro;
  final DailyCondition? condition;
  final String? date;
  final String? humidity;
  final String? precipitation;
  final String? probability;
  final String? pressure;
  final Temperature? temperature;
  final String? visibility;
  final Wind? wind;

  factory DailyForecast.fromJson(JsonMap json) => DailyForecast(
    astro: _asMap(json['astro']) == null
        ? null
        : Astro.fromJson(_asMap(json['astro'])!),
    condition: _asMap(json['cond']) == null
        ? null
        : DailyCondition.fromJson(_asMap(json['cond'])!),
    date: _text(json['date']),
    humidity: _text(json['hum']),
    precipitation: _text(json['pcpn']),
    probability: _text(json['pop']),
    pressure: _text(json['pres']),
    temperature: _asMap(json['tmp']) == null
        ? null
        : Temperature.fromJson(_asMap(json['tmp'])!),
    visibility: _text(json['vis']),
    wind: _asMap(json['wind']) == null
        ? null
        : Wind.fromJson(_asMap(json['wind'])!),
  );

  JsonMap toJson() => {
    'astro': astro?.toJson(),
    'cond': condition?.toJson(),
    'date': date,
    'hum': humidity,
    'pcpn': precipitation,
    'pop': probability,
    'pres': pressure,
    'tmp': temperature?.toJson(),
    'vis': visibility,
    'wind': wind?.toJson(),
  };
}

class Astro {
  const Astro({this.sunrise, this.sunset});

  final String? sunrise;
  final String? sunset;

  factory Astro.fromJson(JsonMap json) =>
      Astro(sunrise: _text(json['sr']), sunset: _text(json['ss']));

  JsonMap toJson() => {'sr': sunrise, 'ss': sunset};
}

class DailyCondition {
  const DailyCondition({
    this.dayCode,
    this.nightCode,
    this.dayText,
    this.nightText,
  });

  final String? dayCode;
  final String? nightCode;
  final String? dayText;
  final String? nightText;

  factory DailyCondition.fromJson(JsonMap json) => DailyCondition(
    dayCode: _text(json['code_d']),
    nightCode: _text(json['code_n']),
    dayText: _text(json['txt_d']),
    nightText: _text(json['txt_n']),
  );

  JsonMap toJson() => {
    'code_d': dayCode,
    'code_n': nightCode,
    'txt_d': dayText,
    'txt_n': nightText,
  };
}

class Temperature {
  const Temperature({this.max, this.min});

  final String? max;
  final String? min;

  factory Temperature.fromJson(JsonMap json) =>
      Temperature(max: _text(json['max']), min: _text(json['min']));

  JsonMap toJson() => {'max': max, 'min': min};
}

class HourlyForecast {
  const HourlyForecast({
    this.date,
    this.humidity,
    this.probability,
    this.pressure,
    this.temperature,
    this.wind,
  });

  final String? date;
  final String? humidity;
  final String? probability;
  final String? pressure;
  final String? temperature;
  final Wind? wind;

  factory HourlyForecast.fromJson(JsonMap json) => HourlyForecast(
    date: _text(json['date']),
    humidity: _text(json['hum']),
    probability: _text(json['pop']),
    pressure: _text(json['pres']),
    temperature: _text(json['tmp']),
    wind: _asMap(json['wind']) == null
        ? null
        : Wind.fromJson(_asMap(json['wind'])!),
  );

  JsonMap toJson() => {
    'date': date,
    'hum': humidity,
    'pop': probability,
    'pres': pressure,
    'tmp': temperature,
    'wind': wind?.toJson(),
  };
}
