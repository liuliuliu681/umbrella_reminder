/// 逐小时天气
class HourlyWeatherModel {
  final DateTime forecastTime;
  final String temperature;
  final String weatherText;
  final int pop;
  final double precip;
  final String weatherIcon;

  const HourlyWeatherModel({
    required this.forecastTime,
    required this.temperature,
    required this.weatherText,
    required this.pop,
    required this.precip,
    required this.weatherIcon,
  });

  /// 从 Open-Meteo hourly 数组数据解析（单条）
  factory HourlyWeatherModel.fromOpenMeteo({
    required String time,
    dynamic temperature,
    required int pop,
    required double precip,
    required int weatherCode,
  }) {
    final temp = temperature is num ? '${temperature.round()}°' : '--°';
    return HourlyWeatherModel(
      forecastTime: DateTime.tryParse(time) ?? DateTime.now(),
      temperature: temp,
      weatherText: _wmoText(weatherCode),
      pop: pop,
      precip: precip,
      weatherIcon: _wmoIcon(weatherCode),
    );
  }

  bool get isRainy => weatherText.contains('雨') || pop >= 50;
  bool get highRainChance => pop >= 50;

  static String _wmoText(int code) {
    if (code == 0) return '晴';
    if (code <= 3) return '多云';
    if (code <= 48) return '雾';
    if (code <= 55) return '小雨';
    if (code <= 57) return '冻雨';
    if (code <= 65) return '中雨';
    if (code <= 67) return '冻雨';
    if (code <= 75) return '雪';
    if (code <= 77) return '雪';
    if (code <= 82) return '阵雨';
    if (code <= 86) return '雪';
    if (code <= 99) return '雷雨';
    return '未知';
  }

  static String _wmoIcon(int code) {
    if (code == 0) return 'sunny';
    if (code <= 3) return 'cloudy';
    if (code <= 48) return 'fog';
    if (code <= 55) return 'light_rain';
    if (code <= 65) return 'rain';
    if (code <= 82) return 'shower';
    if (code <= 99) return 'thunder';
    return 'unknown';
  }
}
