import 'weather_provider.dart';
import 'open_meteo_provider.dart';

/// 天气服务 — 对外统一入口，内部可切换 Provider
class WeatherService {
  WeatherProvider _provider;

  WeatherService() : _provider = OpenMeteoProvider();

  /// 切换天气数据源（预留：接入和风天气时只需换 Provider）
  void setProvider(WeatherProvider provider) {
    _provider = provider;
  }

  Future<WeatherDataBundle?> fetchWeatherData({
    double lat = 31.23,
    double lon = 121.47,
    String cityName = '上海市',
  }) {
    return _provider.fetch(lat: lat, lon: lon, cityName: cityName);
  }

  void dispose() {
    if (_provider is OpenMeteoProvider) {
      (_provider as OpenMeteoProvider).dispose();
    }
  }
}
