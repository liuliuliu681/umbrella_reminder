import '../models/weather_model.dart';
import '../models/hourly_weather_model.dart';

/// 天气数据包
class WeatherDataBundle {
  final WeatherModel current;
  final List<HourlyWeatherModel> hourly;

  const WeatherDataBundle({required this.current, required this.hourly});
}

/// 天气数据源抽象接口
/// 实现此接口即可接入不同天气 API（Open-Meteo / 和风天气 / AccuWeather...）
abstract class WeatherProvider {
  /// 获取当前天气 + 逐小时预报
  Future<WeatherDataBundle?> fetch({
    required double lat,
    required double lon,
    String cityName = '上海市',
  });
}
