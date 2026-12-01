const _typeOne = <String, String>{
  '晴': 'type_one_sunny.png',
  '阴': 'type_one_cloudy.png',
  '多云': 'type_one_cloudy.png',
  '少云': 'type_one_cloudy.png',
  '晴间多云': 'type_one_cloudytosunny.png',
  '小雨': 'type_one_light_rain.png',
  '中雨': 'type_one_light_rain.png',
  '大雨': 'type_one_heavy_rain.png',
  '暴雨': 'type_one_heavy_rain.png',
  '阵雨': 'type_one_thunderstorm.png',
  '雷阵雨': 'type_one_thunder_rain.png',
  '霾': 'type_one_fog.png',
  '雾': 'type_one_fog.png',
  '雪': 'type_one_snow.png',
  '小雪': 'type_one_snow.png',
  '中雪': 'type_one_snow.png',
  '大雪': 'type_one_snow.png',
  '阵雪': 'type_one_snow.png',
};

const _typeTwo = <String, String>{
  '晴': 'type_two_sunny.png',
  '阴': 'type_two_cloudy.png',
  '多云': 'type_two_cloudy.png',
  '少云': 'type_two_cloudy.png',
  '晴间多云': 'type_two_cloudytosunny.png',
  '小雨': 'type_two_light_rain.png',
  '中雨': 'type_two_rain.png',
  '大雨': 'type_two_rain.png',
  '暴雨': 'type_two_rain.png',
  '阵雨': 'type_two_rain.png',
  '雷阵雨': 'type_two_thunderstorm.png',
  '霾': 'type_two_haze.png',
  '雾': 'type_two_fog.png',
  '雨夹雪': 'type_two_snowrain.png',
  '雪': 'type_two_snow.png',
  '小雪': 'type_two_snow.png',
  '中雪': 'type_two_snow.png',
  '大雪': 'type_two_snow.png',
  '阵雪': 'type_two_snow.png',
  '冰雹': 'type_two_hail.png',
};

String weatherIconAsset(String? condition, int iconType) {
  final icons = iconType == 0 ? _typeOne : _typeTwo;
  return 'assets/images/${icons[condition] ?? 'none.png'}';
}

String weatherDialogBackground(String? code) {
  final value = int.tryParse(code ?? '');
  if (value == 100) return 'assets/images/dialog_bg_sunny.png';
  if (value != null && value >= 300 && value <= 406) {
    return 'assets/images/dialog_bg_rainy.png';
  }
  return 'assets/images/dialog_bg_cloudy.png';
}
