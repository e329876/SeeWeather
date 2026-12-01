String normalizeCityName(String city) =>
    city.trim().replaceAll(RegExp('(?:省|市|自治区|特别行政区|地区|盟)'), '');

String dayForWeek(String? value) {
  final date = value == null ? null : DateTime.tryParse(value);
  if (date == null) return value ?? '--';
  const weekdays = ['星期一', '星期二', '星期三', '星期四', '星期五', '星期六', '星期日'];
  return weekdays[date.weekday - 1];
}
