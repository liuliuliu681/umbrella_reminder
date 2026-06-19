import '../theme/weather_theme.dart';
import '../models/weather_model.dart';
import '../models/rain_forecast_result.dart';

class WeatherData {
  final WeatherState state;
  final RainIntensity intensity;
  final WeatherDisplayState displayState;
  final String tip;
  final String subtitle;
  final String timeUntil;
  final String duration;
  final String city;
  final String temperature;
  final String rainProbability;

  const WeatherData({
    required this.state,
    required this.intensity,
    required this.displayState,
    required this.tip,
    required this.subtitle,
    required this.timeUntil,
    required this.duration,
    required this.city,
    required this.temperature,
    required this.rainProbability,
  });

  factory WeatherData.fromApi({
    required RainForecastResult forecast,
    required WeatherModel current,
  }) {
    return WeatherData(
      state: forecast.weatherState,
      intensity: forecast.intensity,
      displayState: forecast.displayState,
      tip: forecast.headline,
      subtitle: forecast.subtitle,
      timeUntil: forecast.timeUntil,
      duration: forecast.duration,
      city: current.cityName,
      temperature: '${current.temperature}°',
      rainProbability: forecast.probability,
    );
  }

  /// 雨天 mock（离线 fallback）
  static const rainy = WeatherData(
    state: WeatherState.rainy,
    intensity: RainIntensity.moderate,
    displayState: WeatherDisplayState.moderateRain,
    tip: '记得带伞',
    subtitle: '明天降雨概率较高，建议携带雨具',
    timeUntil: '1小时后开始',
    duration: '预计持续 3 小时',
    city: '上海市',
    temperature: '26°',
    rainProbability: '85%',
  );

  static const sunny = WeatherData(
    state: WeatherState.sunny,
    intensity: RainIntensity.light,
    displayState: WeatherDisplayState.sunny,
    tip: '天气晴朗',
    subtitle: '全天无降雨，安心出门',
    timeUntil: '全天',
    duration: '无降雨',
    city: '上海市',
    temperature: '28°',
    rainProbability: '低',
  );

  static const loading = WeatherData(
    state: WeatherState.sunny,
    intensity: RainIntensity.light,
    displayState: WeatherDisplayState.sunny,
    tip: '加载中...',
    subtitle: '正在获取天气数据',
    timeUntil: '--',
    duration: '--',
    city: '--',
    temperature: '--°',
    rainProbability: '--',
  );

  static const error = WeatherData(
    state: WeatherState.rainy,
    intensity: RainIntensity.light,
    displayState: WeatherDisplayState.overcast,
    tip: '天气获取失败',
    subtitle: '请检查网络后下拉刷新',
    timeUntil: '--',
    duration: '--',
    city: '--',
    temperature: '--°',
    rainProbability: '--',
  );
}

// ═══════════════════════════════════════════════════════════
// MockData 已归档至 debug/mock_data.dart
// 保留作离线调试 / UI 回归测试 / Widget 验证用途
// ═══════════════════════════════════════════════════════════
