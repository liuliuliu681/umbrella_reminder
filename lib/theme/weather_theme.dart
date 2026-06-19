import 'package:flutter/material.dart';

/// 天气主题数据 —— 所有页面通过 WeatherThemeScope 获取此对象来决定配色
class WeatherTheme {
  final WeatherState state;

  const WeatherTheme(this.state);

  bool get isRainy => state == WeatherState.rainy;

  // ── 背景 ──
  Color get scaffoldBg =>
      isRainy ? const Color(0xFF021024) : const Color(0xFFDCE8F5);

  BoxDecoration get bgDecoration => BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isRainy
              ? const [Color(0xFF02173A), Color(0xFF021024)]
              : const [Color(0xFFDCE8F5), Color(0xFFEAF3FB)],
        ),
      );

  // ── 卡片 ──
  Color get cardBg =>
      isRainy ? const Color(0xFF052659) : const Color(0xFFFFFFFF);

  Color get cardShadow =>
      isRainy ? const Color(0x99052159) : const Color(0x1A5483B3);

  Color get cardBorder =>
      isRainy ? const Color(0x1F5483B3) : const Color(0x15AABBCC);

  BoxDecoration cardDecoration({double radius = 20}) => BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: cardShadow,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: cardBorder, width: 0.8),
      );

  // ── 文字 ──
  Color get textPrimary =>
      isRainy ? const Color(0xFFFFFFFF) : const Color(0xFF1A2A3A);

  Color get textSecondary =>
      isRainy ? const Color(0xFF7DA0CA) : const Color(0xFF6B8AAA);

  // ── 强调 / 高亮 / icon ──
  Color get accent => const Color(0xFF5483B3);

  Color get highlight =>
      isRainy ? const Color(0xFFC1E8FF) : const Color(0xFF3A6D9E);

  Color get iconBg =>
      isRainy ? const Color(0x1F5483B3) : const Color(0x10AABBCC);

  // ── 导航栏 ──
  Color get navBarBg =>
      isRainy ? const Color(0xFF052659) : const Color(0xFFFFFFFF);

  Color get navBarSelectedIcon =>
      isRainy ? const Color(0xFFC1E8FF) : const Color(0xFF3A6D9E);

  Color get navBarUnselectedIcon =>
      isRainy ? const Color(0xFF7DA0CA) : const Color(0xFF8AAAAA);

  Color get navBarSelectedText =>
      isRainy ? const Color(0xFFC1E8FF) : const Color(0xFF3A6D9E);

  Color get navBarUnselectedText =>
      isRainy ? const Color(0xFF7DA0CA) : const Color(0xFF8AAAAA);

  Color get navBarIndicator =>
      isRainy ? const Color(0x335483B3) : const Color(0x185483B3);

  NavigationBarThemeData get navBarTheme => NavigationBarThemeData(
        backgroundColor: navBarBg,
        indicatorColor: navBarIndicator,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: navBarSelectedText);
          }
          return TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: navBarUnselectedText);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: navBarSelectedIcon);
          }
          return IconThemeData(color: navBarUnselectedIcon);
        }),
      );

  // ── 主卡片的渐变色 ──
  LinearGradient get mainCardGradient => isRainy
      ? const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF052659), Color(0xFF0A3270)],
        )
      : const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF0F5FA)],
        );

  List<BoxShadow> get mainCardShadow => isRainy
      ? [
          BoxShadow(
            color: const Color(0x99052159),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: const Color(0x145483B3),
            blurRadius: 60,
            offset: const Offset(0, -10),
          ),
        ]
      : [
          BoxShadow(
            color: const Color(0x1A5483B3),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ];

  // ── 主卡片内部 icon 容器 ──
  Color get mainIconBg =>
      isRainy ? const Color(0x1F5483B3) : const Color(0x18FFB74D);

  Color get mainIconBorder =>
      isRainy ? const Color(0x2EC1E8FF) : const Color(0x20FFB74D);

  Color get mainIconGlow =>
      isRainy ? const Color(0x26C1E8FF) : const Color(0x30FFB74D);

  Color get mainIconColor =>
      isRainy ? const Color(0xFFC1E8FF) : const Color(0xFFFFB74D);

  // ── 底部 chip ──
  Color get chipBg =>
      isRainy ? const Color(0x0FFFFFFF) : const Color(0x0A1A2A3A);

  // ── 按钮 ──
  Color get outlineBorder =>
      isRainy ? const Color(0xFF5483B3) : const Color(0xFFAABBCC);

  Color get outlineFg =>
      isRainy ? const Color(0xFFC1E8FF) : const Color(0xFF3A6D9E);

  // ── 设置列表项 trailing 标签 ──
  Color get trailingBg =>
      isRainy ? const Color(0x265483B3) : const Color(0x15AABBCC);

  Color get trailingText =>
      isRainy ? const Color(0xFFC1E8FF) : const Color(0xFF3A6D9E);

  // ── 权限卡片 ──
  Color get permIconBgGranted =>
      isRainy ? const Color(0x335483B3) : const Color(0x205483B3);

  Color get permIconBgDenied =>
      isRainy ? const Color(0x1A5483B3) : const Color(0x10AABBCC);
}

/// 天气状态枚举
enum WeatherState { rainy, sunny }

/// 降雨强度
enum RainIntensity { light, moderate, heavy }

/// 首页展示状态（雨天/晴天各自细分）
enum WeatherDisplayState {
  sunny,
  cloudy,
  overcast,
  lightRain,
  moderateRain,
  heavyRain,
}

extension WeatherDisplayStateX on WeatherDisplayState {
  bool get isRainy =>
      this == WeatherDisplayState.lightRain ||
      this == WeatherDisplayState.moderateRain ||
      this == WeatherDisplayState.heavyRain;

  String get headline => switch (this) {
        WeatherDisplayState.sunny => '天气晴朗',
        WeatherDisplayState.cloudy => '多云',
        WeatherDisplayState.overcast => '阴天',
        WeatherDisplayState.lightRain => '小雨',
        WeatherDisplayState.moderateRain => '中雨',
        WeatherDisplayState.heavyRain => '大雨',
      };

  String defaultSubtitle(String timeUntil, String duration) => switch (this) {
        WeatherDisplayState.sunny => '全天无降雨，安心出门',
        WeatherDisplayState.cloudy => '今天降雨概率较低',
        WeatherDisplayState.overcast => '暂无降雨',
        WeatherDisplayState.lightRain => '$timeUntil · $duration',
        WeatherDisplayState.moderateRain => '$timeUntil · $duration',
        WeatherDisplayState.heavyRain => '$timeUntil · $duration',
      };
}
