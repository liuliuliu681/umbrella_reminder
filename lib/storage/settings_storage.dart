import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class SettingsStorage {
  static const _fileName = 'umbrella_settings.json';

  Map<String, dynamic> _data = {};
  String _path = '';
  bool _saveScheduled = false;

  SettingsStorage._();

  static Future<SettingsStorage> init() async {
    final s = SettingsStorage._();
    final dir = await getApplicationDocumentsDirectory();
    s._path = '${dir.path}${Platform.pathSeparator}$_fileName';
    await s._load();
    return s;
  }

  Future<void> _load() async {
    try {
      final file = File(_path);
      if (await file.exists()) {
        final content = await file.readAsString();
        _data = jsonDecode(content) as Map<String, dynamic>;
      }
    } catch (_) {
      _data = {};
    }
    _resetIfNewDay();
  }

  /// 防抖写入：多个连续 setter 调用合并为一次文件写入，避免竞态导致 JSON 损坏
  void _scheduleSave() {
    if (_saveScheduled) return;
    _saveScheduled = true;
    scheduleMicrotask(() {
      _saveScheduled = false;
      _save();
    });
  }

  Future<void> _save() async {
    try {
      final file = File(_path);
      await file.writeAsString(jsonEncode(_data));
    } catch (e) {
      debugPrint('[Storage] 写入失败: $e');
    }
  }

  // ── 每日重置 ──
  void _resetIfNewDay() {
    final saved = _data['_today'] as String?;
    final today = _todayStr();
    if (saved != today) {
      _data['_today'] = today;
      for (int i = 0; i < 3; i++) {
        _data.remove('_sent_$i');
      }
      _save();
    }
  }

  // ════════════════════════════════════════
  // 定位缓存
  // ════════════════════════════════════════
  double get lastLat => (_data['last_lat'] as num?)?.toDouble() ?? 0;
  double get lastLon => (_data['last_lon'] as num?)?.toDouble() ?? 0;
  String get lastCity => _data['last_city'] as String? ?? '上海市';

  set lastLat(double v) { _data['last_lat'] = v; _scheduleSave(); }
  set lastLon(double v) { _data['last_lon'] = v; _scheduleSave(); }
  set lastCity(String v) { _data['last_city'] = v; _scheduleSave(); }

  /// 定位缓存时间戳（毫秒）
  int get locationTimestamp => _data['location_ts'] as int? ?? 0;
  set locationTimestamp(int v) { _data['location_ts'] = v; _scheduleSave(); }

  /// 定位缓存是否在有效期内（默认 1 小时）
  bool get isLocationFresh {
    final ts = locationTimestamp;
    if (ts == 0) return false;
    final age = DateTime.now().millisecondsSinceEpoch - ts;
    return age < const Duration(hours: 1).inMilliseconds;
  }

  // ════════════════════════════════════════
  // 天气缓存（秒开用）
  // ════════════════════════════════════════
  String get cachedWeatherCity => _data['wx_city'] as String? ?? '';
  String get cachedWeatherTemp => _data['wx_temp'] as String? ?? '';
  String get cachedWeatherState => _data['wx_state'] as String? ?? 'sunny';
  String get cachedWeatherProb => _data['wx_prob'] as String? ?? '';
  String get cachedWeatherTimeUntil => _data['wx_time'] as String? ?? '';
  String get cachedWeatherDuration => _data['wx_dur'] as String? ?? '';
  String get cachedWeatherHeadline => _data['wx_head'] as String? ?? '';
  String get cachedWeatherSubtitle => _data['wx_sub'] as String? ?? '';

  int get weatherCacheTimestamp => _data['wx_ts'] as int? ?? 0;
  set weatherCacheTimestamp(int v) { _data['wx_ts'] = v; _scheduleSave(); }

  bool get hasWeatherCache => cachedWeatherCity.isNotEmpty;

  /// 天气缓存是否在有效期内（30 分钟）
  bool get isWeatherCacheFresh {
    final ts = weatherCacheTimestamp;
    if (ts == 0) return false;
    final age = DateTime.now().millisecondsSinceEpoch - ts;
    return age < const Duration(minutes: 30).inMilliseconds;
  }

  Future<void> saveWeatherCache({
    required String city,
    required String temp,
    required String displayState,
    required String probability,
    required String timeUntil,
    required String duration,
    required String headline,
    required String subtitle,
  }) async {
    _data['wx_city'] = city;
    _data['wx_temp'] = temp;
    _data['wx_state'] = displayState;
    _data['wx_prob'] = probability;
    _data['wx_time'] = timeUntil;
    _data['wx_dur'] = duration;
    _data['wx_head'] = headline;
    _data['wx_sub'] = subtitle;
    _data['wx_ts'] = DateTime.now().millisecondsSinceEpoch;
    await _save();
  }

  // ════════════════════════════════════════
  // 提醒设置
  // ════════════════════════════════════════
  int get reminderCount => _data['reminder_count'] as int? ?? 2;
  set reminderCount(int v) { _data['reminder_count'] = v.clamp(1, 3); _scheduleSave(); }

  List<String> get reminderTimes {
    final raw = _data['reminder_times'] as List<dynamic>?;
    if (raw != null && raw.length == 3) return raw.cast<String>();
    return ['21:00', '08:00', '12:00'];
  }

  set reminderTimes(List<String> v) { _data['reminder_times'] = v; _scheduleSave(); }

  String getReminderTime(int index) => reminderTimes[index];
  Future<void> setReminderTime(int index, String time) async {
    final list = List<String>.from(reminderTimes);
    list[index] = time;
    reminderTimes = list;
  }

  int get rainThreshold => _data['rain_threshold'] as int? ?? 50;
  set rainThreshold(int v) { _data['rain_threshold'] = v; _scheduleSave(); }

  // ════════════════════════════════════════
  // 今日提醒记录
  // ════════════════════════════════════════
  bool isReminderSentToday(int index) => _data['_sent_$index'] as bool? ?? false;

  int get totalSentToday {
    int c = 0;
    for (int i = 0; i < 3; i++) {
      if (isReminderSentToday(i)) c++;
    }
    return c;
  }

  bool get canRemindToday => totalSentToday < reminderCount;

  Future<void> markReminderSent(int index) async {
    _data['_sent_$index'] = true;
    await _save();
  }

  static String _todayStr() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }
}
