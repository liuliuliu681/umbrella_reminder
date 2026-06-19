import 'package:flutter/material.dart';
import '../theme/weather_theme.dart';
import '../theme/weather_theme_controller.dart';
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = WeatherThemeScope.themeOf(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            children: [
              // ── 顶部关闭按钮 ──
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded, color: theme.textSecondary),
                ),
              ),

              // ── App Logo ──
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: theme.isRainy
                        ? [const Color(0xFF1A5483), const Color(0xFF052659)]
                        : [const Color(0xFFFFB74D), const Color(0xFFF57C00)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: theme.isRainy
                          ? const Color(0x40C1E8FF)
                          : const Color(0x30FFB74D),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.umbrella_rounded,
                  size: 44,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),

              // ── App 名称 ──
              Text(
                '记得带伞',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: theme.textPrimary,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),

              // ── Slogan ──
              Text(
                '下雨之前提醒你',
                style: TextStyle(
                  fontSize: 15,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),

              // ── 版本号 ──
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.iconBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'v1.0.0',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // ── 功能简介 ──
              _sectionCard(
                theme,
                title: '功能简介',
                child: Column(
                  children: [
                    _featureItem(theme, Icons.wb_sunny_rounded, '自动识别天气', '实时获取天气数据，秒开缓存'),
                    const SizedBox(height: 10),
                    _featureItem(theme, Icons.notifications_active_rounded, '智能带伞提醒', '下雨前发送通知，每天最多3次'),
                    const SizedBox(height: 10),
                    _featureItem(theme, Icons.widgets_rounded, '桌面组件', '不打开 App 也能一眼看到带伞提醒'),
                    const SizedBox(height: 10),
                    _featureItem(theme, Icons.battery_saver_rounded, '低功耗后台', '缓存优先 + 按需刷新，省电省流量'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── 权限说明 ──
              _sectionCard(
                theme,
                title: '权限说明',
                child: Column(
                  children: [
                    _permItem(
                      theme,
                      icon: Icons.location_on_outlined,
                      title: '定位权限',
                      desc: '用于获取当前位置的天气信息。\n定位缓存有效期 1 小时，减少 GPS 调用。',
                    ),
                    const SizedBox(height: 12),
                    _permItem(
                      theme,
                      icon: Icons.notifications_outlined,
                      title: '通知权限',
                      desc: '用于在降雨前发送带伞提醒。\n仅在检测到降雨时推送，不会打扰你。',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── 网络权限 ──
              _sectionCard(
                theme,
                title: '数据来源',
                child: Column(
                  children: [
                    _featureItem(theme, Icons.public_rounded, 'Open-Meteo 开放天气 API', '无需 API Key，免费开源'),
                    const SizedBox(height: 10),
                    _featureItem(theme, Icons.shield_outlined, '无数据收集', '不上传任何个人信息，隐私安全'),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ── 按钮行 ──
              Row(
                children: [
                  Expanded(
                    child: _actionButton(
                      theme,
                      icon: Icons.system_update_rounded,
                      label: '检查更新',
                      onTap: () => _showSnackBar(context, '当前已是最新版本'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _actionButton(
                      theme,
                      icon: Icons.mail_outline_rounded,
                      label: '问题反馈',
                      onTap: () => _showSnackBar(context, '功能开发中，感谢关注'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // ── 底部版权 ──
              Text(
                'Made with ☂️',
                style: TextStyle(
                  fontSize: 12,
                  color: theme.textSecondary.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionCard(
    WeatherTheme theme, {
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _featureItem(WeatherTheme theme, IconData icon, String title, String desc) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: theme.iconBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: theme.accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: theme.textPrimary,
                ),
              ),
              Text(
                desc,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _permItem(
    WeatherTheme theme, {
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: theme.iconBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: theme.accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: theme.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actionButton(
    WeatherTheme theme, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 17),
      label: Text(label, style: const TextStyle(fontSize: 13)),
      style: OutlinedButton.styleFrom(
        foregroundColor: theme.outlineFg,
        side: BorderSide(color: theme.outlineBorder),
        padding: const EdgeInsets.symmetric(vertical: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  void _showSnackBar(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
