import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/rain_forecast_result.dart';
import '../theme/weather_theme.dart';

final NotificationService notificationService = NotificationService();

class NotificationService {
  static const _channelId = 'umbrella_reminder_v2';
  static const _channelName = '带伞提醒';
  static const _channelDesc = '下雨前发送带伞通知';
  static const _smallIcon = '@drawable/ic_notification';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  // Reserved for diagnostics / future developer mode
  String _lastError = '';

  String get lastError => _lastError;

  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Shanghai'));
    } catch (_) {
      // fallback: 用系统时区偏移近似匹配
      final offset = DateTime.now().timeZoneOffset;
      final name = 'UTC${offset.isNegative ? '-' : '+'}${offset.inHours.abs()}';
      tz.setLocalLocation(tz.getLocation(name));
    }
    debugPrint('[Notify] timezone initialized, local=${tz.local}');

    const androidSettings =
        AndroidInitializationSettings('@drawable/ic_notification');

    const settings = InitializationSettings(android: androidSettings);

    final result = await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (r) {
        debugPrint('[Notify] 用户点击通知: id=${r.id}');
      },
    );

    debugPrint('[Notify] initialize 返回: $result');

    // 创建渠道
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      const channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDesc,
        importance: Importance.high,
        enableVibration: true,
        showBadge: true,
      );
      await android.createNotificationChannel(channel);
      debugPrint('[Notify] 渠道已创建: $_channelId');
    }

    _initialized = true;
    debugPrint('[Notify] ✅ init 完成');
  }

  Future<bool> requestPermission() async {
    debugPrint('[Notify] requestPermission...');
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;

    try {
      final granted = await android.requestNotificationsPermission();
      debugPrint('[Notify] requestNotificationsPermission → $granted');
      return granted ?? true;  // null on pre-33 Android: notifications always on
    } catch (e) {
      debugPrint('[Notify] requestPermission not supported (pre-33 Android): $e');
      return true;  // pre-33 Android: notifications always enabled
    }
  }

  Future<bool> isEnabled() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    try {
      final v = await android.areNotificationsEnabled();
      debugPrint('[Notify] areNotificationsEnabled → $v');
      return v ?? false;
    } catch (e) {
      debugPrint('[Notify] ❌ isEnabled 异常: $e');
      return false;
    }
  }

  /// 夜间预提醒
  Future<bool> showNightReminder() async {
    debugPrint('[Notify] === 夜间预提醒 ===');
    return showSimple(
      title: '☔ 明天可能下雨',
      body: '建议出门前带伞',
    );
  }

  Future<bool> showProximityReminder() async {
    debugPrint('[Notify] === 临近降雨提醒 ===');
    return showSimple(
      title: '🌧 即将下雨',
      body: '未来2小时可能降雨',
    );
  }

  /// 测试通知
  Future<bool> showUmbrellaReminder({
    required RainForecastResult forecast,
  }) async {
    debugPrint('[Notify] === showUmbrellaReminder ===');
    if (!_initialized) {
      debugPrint('[Notify] 未初始化，先 init');
      await init();
    }

    final title = _buildTitle(forecast);
    final body = _buildBody(forecast);
    debugPrint('[Notify] 标题="$title" 内容="$body"');

    try {
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        autoCancel: true,
        icon: _smallIcon,
      );

      const details = NotificationDetails(android: androidDetails);

      debugPrint('[Notify] 调用 show(id=0)...');
      await _plugin.show(0, title, body, details);
      debugPrint('[Notify] ✅ show() 返回成功');
      return true;
    } catch (e) {
      _lastError = '$e';
      debugPrint('[Notify] ❌ show() 异常: $e');
      return false;
    }
  }

  /// 简单通知（固定标题+内容）
  Future<bool> showSimple({
    required String title,
    required String body,
    int id = 0,
  }) async {
    if (!_initialized) await init();
    debugPrint('[Notify] 标题="$title" 内容="$body"');

    try {
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        autoCancel: true,
        icon: _smallIcon,
      );
      const details = NotificationDetails(android: androidDetails);
      await _plugin.show(id, title, body, details);
      debugPrint('[Notify] ✅ show() 返回成功');
      return true;
    } catch (e) {
      _lastError = '$e';
      debugPrint('[Notify] ❌ show() 异常: $e');
      return false;
    }
  }

  /// 后台定时通知：关闭 App 后到点自动弹出
  Future<bool> scheduleAt({
    required String title,
    required String body,
    required DateTime when,
    int id = 1,
  }) async {
    if (!_initialized) await init();
    debugPrint('[Notify] 预约通知: "$title" @ ${when.hour}:${when.minute}');

    try {
      final tz.TZDateTime scheduled = tz.TZDateTime.from(when, tz.local);
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        autoCancel: true,
        icon: _smallIcon,
      );
      const details = NotificationDetails(android: androidDetails);
      await _plugin.zonedSchedule(id, title, body, scheduled, details,
          androidScheduleMode: AndroidScheduleMode.alarmClock,
          matchDateTimeComponents: DateTimeComponents.time);
      debugPrint('[Notify] ✅ 预约成功 id=$id @ ${when.hour}:${when.minute}:${when.second} mode=alarmClock');
      return true;
    } catch (e) {
      _lastError = '$e';
      debugPrint('[Notify] ❌ 预约异常: $e');
      return false;
    }
  }

  String _buildTitle(RainForecastResult forecast) => switch (forecast.intensity) {
        RainIntensity.light => '☔ 明天可能下雨',
        RainIntensity.moderate => '🌧 明天记得带伞',
        RainIntensity.heavy => '⛈ 明天有明显降雨',
      };

  String _buildBody(RainForecastResult forecast) => switch (forecast.intensity) {
        RainIntensity.light => '记得出门前看看天气',
        RainIntensity.moderate => '未来几小时可能降雨，建议携带雨具',
        RainIntensity.heavy => '出门一定记得带伞',
      };

}

void debugPrint(String msg) {
  final ts = DateTime.now().toIso8601String().substring(11, 19);
  // ignore: avoid_print
  print('[$ts] $msg');
}
