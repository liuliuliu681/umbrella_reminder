/// 当前天气
class WeatherModel {
  final String cityName;
  final String temperature;
  final String weatherText;
  final String weatherIcon;
  final String humidity;
  final String windDir;
  final String precip;
  final DateTime updateTime;

  const WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.weatherText,
    required this.weatherIcon,
    required this.humidity,
    required this.windDir,
    required this.precip,
    required this.updateTime,
  });

  /// 从 Open-Meteo current 数据解析
  factory WeatherModel.fromOpenMeteo(
      Map<String, dynamic> json, String cityName) {
    final temp = json['temperature_2m'];
    final humidity = json['relative_humidity_2m'];
    final code = json['weather_code'];
    final precip = json['precipitation'];
    final windDir = json['wind_direction_10m'];

    return WeatherModel(
      cityName: cityName,
      temperature: temp is num ? '${temp.round()}' : '--',
      weatherText: _wmoText(code is int ? code : 0),
      weatherIcon: _wmoIcon(code is int ? code : 0),
      humidity: humidity is num ? '${humidity.round()}%' : '--',
      windDir: windDir is num ? _windDirText(windDir.toInt()) : '--',
      precip: precip is num ? '${precip.toStringAsFixed(1)}mm' : '0.0mm',
      updateTime: DateTime.now(),
    );
  }

  int get tempInt => int.tryParse(temperature) ?? 0;

  /// WMO Weather Code → 中文
  static String _wmoText(int code) {
    if (code == 0) return '晴';
    if (code <= 3) return '多云';
    if (code <= 48) return '雾';
    if (code <= 55) return '小雨';
    if (code <= 57) return '冻雨';
    if (code <= 65) return '雨';
    if (code <= 67) return '冻雨';
    if (code <= 75) return '雪';
    if (code <= 77) return '雪';
    if (code <= 82) return '阵雨';
    if (code <= 86) return '雪';
    if (code <= 99) return '雷雨';
    return '未知';
  }

  /// WMO Weather Code → 图标代码字符串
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

  static String _windDirText(int degree) {
    if (degree < 23 || degree >= 338) return '北风';
    if (degree < 68) return '东北风';
    if (degree < 113) return '东风';
    if (degree < 158) return '东南风';
    if (degree < 203) return '南风';
    if (degree < 248) return '西南风';
    if (degree < 293) return '西风';
    return '西北风';
  }
}
