import '../models/hourly_weather_model.dart';
import '../models/rain_forecast_result.dart';
import '../theme/weather_theme.dart';

class RainAnalyzer {
  RainForecastResult analyze(List<HourlyWeatherModel> hourly) {
    if (hourly.isEmpty) return RainForecastResult.error;

    final now = DateTime.now();
    final upcoming = hourly.where((h) => h.forecastTime.isAfter(now)).toList();
    if (upcoming.isEmpty) return RainForecastResult.sunny;

    final rainHours = upcoming.where((h) => h.highRainChance).toList();

    if (rainHours.isEmpty) {
      return _buildNonRainResult(upcoming);
    }

    return _buildRainyResult(upcoming, rainHours, now);
  }

  /// 无降雨 → 根据天气码判断晴天/多云/阴天
  RainForecastResult _buildNonRainResult(List<HourlyWeatherModel> upcoming) {
    final codes = upcoming.map((h) => h.weatherIcon).toList();
    final displayState = _classifyNonRain(codes);

    final maxPop = upcoming.map((h) => h.pop).reduce((a, b) => a > b ? a : b);

    return RainForecastResult(
      weatherState: WeatherState.sunny,
      intensity: RainIntensity.light,
      displayState: displayState,
      headline: displayState.headline,
      subtitle: displayState.defaultSubtitle('全天', '无降雨'),
      timeUntil: '全天',
      duration: '无降雨',
      probability: maxPop > 20 ? '$maxPop%' : '低',
    );
  }

  RainForecastResult _buildRainyResult(
    List<HourlyWeatherModel> upcoming,
    List<HourlyWeatherModel> rainHours,
    DateTime now,
  ) {
    final firstRain = rainHours.first;
    final hoursUntilRain = firstRain.forecastTime.difference(now).inHours;
    final consecutive = _countConsecutiveRain(rainHours, upcoming);
    final avgPop =
        rainHours.fold(0, (sum, h) => sum + h.pop) ~/ rainHours.length;

    final intensity = _classifyIntensity(avgPop);
    final displayState = intensity == RainIntensity.heavy
        ? WeatherDisplayState.heavyRain
        : intensity == RainIntensity.moderate
            ? WeatherDisplayState.moderateRain
            : WeatherDisplayState.lightRain;

    String timeUntilText;
    if (hoursUntilRain <= 0) {
      timeUntilText = '正在下雨';
    } else if (hoursUntilRain == 1) {
      timeUntilText = '1小时后开始';
    } else {
      timeUntilText = '$hoursUntilRain小时后开始';
    }

    String durationText;
    if (consecutive == 1) {
      durationText = '预计持续 1 小时';
    } else {
      durationText = '预计持续 $consecutive 小时';
    }

    String headline;
    if (hoursUntilRain <= 0) {
      headline = '正在下雨';
    } else if (hoursUntilRain <= 3) {
      headline = '记得带伞';
    } else {
      headline = '明天记得带伞';
    }

    return RainForecastResult(
      weatherState: WeatherState.rainy,
      intensity: intensity,
      displayState: displayState,
      headline: headline,
      subtitle: displayState.defaultSubtitle(timeUntilText, durationText),
      timeUntil: timeUntilText,
      duration: durationText,
      probability: '${rainHours.first.pop}%',
    );
  }

  /// 根据天气码判断非降雨展示状态
  WeatherDisplayState _classifyNonRain(List<String> codes) {
    int sunny = 0, cloudy = 0, overcast = 0;
    for (final c in codes) {
      if (c == 'sunny') {
        sunny++;
      } else if (c == 'cloudy') {
        cloudy++;
      } else {
        overcast++;
      }
    }
    if (sunny > cloudy && sunny > overcast) return WeatherDisplayState.sunny;
    if (cloudy > sunny && cloudy > overcast) return WeatherDisplayState.cloudy;
    return WeatherDisplayState.overcast;
  }

  int _countConsecutiveRain(
    List<HourlyWeatherModel> rainHours,
    List<HourlyWeatherModel> allHours,
  ) {
    if (rainHours.isEmpty) return 0;
    final firstIdx = allHours.indexOf(rainHours.first);
    int count = 0;
    for (int i = firstIdx; i < allHours.length; i++) {
      if (allHours[i].highRainChance) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  RainIntensity _classifyIntensity(int avgPop) {
    if (avgPop >= 80) return RainIntensity.heavy;
    if (avgPop >= 60) return RainIntensity.moderate;
    return RainIntensity.light;
  }
}
