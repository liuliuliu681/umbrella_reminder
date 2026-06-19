import '../theme/weather_theme.dart';

class RainForecastResult {
  final WeatherState weatherState;
  final RainIntensity intensity;
  final WeatherDisplayState displayState;
  final String headline;
  final String subtitle;
  final String timeUntil;
  final String duration;
  final String probability;

  const RainForecastResult({
    required this.weatherState,
    required this.intensity,
    required this.displayState,
    required this.headline,
    required this.subtitle,
    required this.timeUntil,
    required this.duration,
    required this.probability,
  });

  static const sunny = RainForecastResult(
    weatherState: WeatherState.sunny,
    intensity: RainIntensity.light,
    displayState: WeatherDisplayState.sunny,
    headline: '天气晴朗',
    subtitle: '全天无降雨，安心出门',
    timeUntil: '全天',
    duration: '无降雨',
    probability: '低',
  );

  static const loading = RainForecastResult(
    weatherState: WeatherState.sunny,
    intensity: RainIntensity.light,
    displayState: WeatherDisplayState.sunny,
    headline: '加载中...',
    subtitle: '正在获取天气数据',
    timeUntil: '--',
    duration: '--',
    probability: '--',
  );

  static const error = RainForecastResult(
    weatherState: WeatherState.rainy,
    intensity: RainIntensity.light,
    displayState: WeatherDisplayState.overcast,
    headline: '天气获取失败',
    subtitle: '请检查网络后下拉刷新',
    timeUntil: '--',
    duration: '--',
    probability: '--',
  );
}
