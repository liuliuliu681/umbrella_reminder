import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/weather_model.dart';
import '../models/hourly_weather_model.dart';
import 'weather_provider.dart';

/// Open-Meteo 免费天气 API 实现
/// 无需 API Key，无域名限制，适用于全球
/// 文档: https://open-meteo.com/
class OpenMeteoProvider implements WeatherProvider {
  static const _timeout = Duration(seconds: 15);
  static const _retryDelay = Duration(seconds: 2);
  static const _maxRetries = 1;
  static const _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  final HttpClient _client;

  OpenMeteoProvider() : _client = HttpClient() {
    _client.connectionTimeout = const Duration(seconds: 10);
  }

  void dispose() => _client.close();

  @override
  Future<WeatherDataBundle?> fetch({
    required double lat,
    required double lon,
    String cityName = '上海市',
  }) async {
    for (int attempt = 0; attempt <= _maxRetries; attempt++) {
      try {
        return await _doFetch(lat, lon, cityName).timeout(_timeout);
      } catch (e) {
        if (attempt < _maxRetries) {
          debugPrint('[Weather] attempt ${attempt + 1} failed, retrying in ${_retryDelay.inSeconds}s: $e');
          await Future.delayed(_retryDelay);
        } else {
          debugPrint('[Weather] all attempts failed: $e');
          return null;
        }
      }
    }
    return null;
  }

  Future<WeatherDataBundle?> _doFetch(
    double lat,
    double lon,
    String cityName,
  ) async {
    final uri = Uri.parse(
      '$_baseUrl'
      '?latitude=$lat&longitude=$lon'
      '&current=temperature_2m,relative_humidity_2m,weather_code,precipitation,wind_direction_10m'
      '&hourly=precipitation_probability,precipitation,weather_code,temperature_2m'
      '&timezone=Asia/Shanghai&forecast_hours=24',
    );

    final request = await _client.getUrl(uri);
    final response = await request.close();
    if (response.statusCode != 200) {
      throw HttpException('HTTP ${response.statusCode}');
    }

    final body = await response.transform(utf8.decoder).join();
    final json = jsonDecode(body) as Map<String, dynamic>;

    final currentJson = json['current'] as Map<String, dynamic>?;
    if (currentJson == null) throw FormatException('missing current data');
    final current = WeatherModel.fromOpenMeteo(currentJson, cityName);

    final hourlyJson = json['hourly'] as Map<String, dynamic>?;
    if (hourlyJson == null) throw FormatException('missing hourly data');
    final hourly = _parseHourly(hourlyJson);
    if (hourly.isEmpty) throw FormatException('empty hourly data');

    return WeatherDataBundle(current: current, hourly: hourly);
  }

  List<HourlyWeatherModel> _parseHourly(Map<String, dynamic> json) {
    final times = (json['time'] as List<dynamic>?) ?? [];
    final pops = (json['precipitation_probability'] as List<dynamic>?) ?? [];
    final precips = (json['precipitation'] as List<dynamic>?) ?? [];
    final codes = (json['weather_code'] as List<dynamic>?) ?? [];
    final temps = (json['temperature_2m'] as List<dynamic>?) ?? [];

    final results = <HourlyWeatherModel>[];
    for (int i = 0; i < times.length; i++) {
      if (i >= pops.length) break;
      results.add(HourlyWeatherModel.fromOpenMeteo(
        time: times[i] as String,
        temperature: i < temps.length ? temps[i] : null,
        pop: pops[i] is int ? pops[i] : (pops[i] as num).toInt(),
        precip: precips[i] is double
            ? precips[i]
            : (precips[i] as num).toDouble(),
        weatherCode: codes[i] is int ? codes[i] : (codes[i] as num).toInt(),
      ));
    }
    return results;
  }
}
