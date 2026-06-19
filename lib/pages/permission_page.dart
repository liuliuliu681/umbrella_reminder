import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../theme/weather_theme_controller.dart';
import '../services/notification_service.dart';
import '../widgets/permission/permission_card.dart';

class PermissionPage extends StatefulWidget {
  const PermissionPage({super.key});

  @override
  State<PermissionPage> createState() => _PermissionPageState();
}

class _PermissionPageState extends State<PermissionPage> {
  bool _notifyGranted = false;
  bool _locationGranted = false;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    final notify = await notificationService.isEnabled();
    final loc = await Geolocator.checkPermission();
    final locGranted = loc == LocationPermission.always ||
        loc == LocationPermission.whileInUse;
    if (mounted) {
      setState(() {
        _notifyGranted = notify;
        _locationGranted = locGranted;
      });
    }
  }

  Future<void> _requestNotification() async {
    final granted = await notificationService.requestPermission();
    if (mounted) {
      setState(() => _notifyGranted = granted);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(granted ? '通知权限已开启' : '请在系统设置中开启'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _requestLocation() async {
    final permission = await Geolocator.requestPermission();
    final granted = permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
    if (mounted) {
      setState(() => _locationGranted = granted);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(granted ? '定位权限已开启' : '请在系统设置中开启'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = WeatherThemeScope.themeOf(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 8, bottom: 8),
              child: Text(
                '权限管理',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: theme.textPrimary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 20),
              child: Text(
                '开启以下权限以获得完整的提醒体验',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: theme.textSecondary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: PermissionCard(
                icon: Icons.notifications_active_rounded,
                title: '通知权限',
                subtitle: '用于发送带伞提醒通知',
                granted: _notifyGranted,
                onTap: _notifyGranted ? null : _requestNotification,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: PermissionCard(
                icon: Icons.location_on_rounded,
                title: '定位权限',
                subtitle: '用于获取当前位置的天气信息',
                granted: _locationGranted,
                onTap: _locationGranted ? null : _requestLocation,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
