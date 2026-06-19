# ☂️ 记得带伞

**下雨之前提醒你** — Android 桌面天气助手，自动识别天气并在下雨前发送带伞提醒。

<p align="center">
  <img src="screenshots/home.png" width="280" alt="首页截图">
</p>

## ✨ 功能

| 功能 | 说明 |
|------|------|
| 🌤 **自动识别天气** | 基于 Open-Meteo 免费 API，实时获取天气数据，秒开缓存 |
| 🔔 **智能带伞提醒** | 分析未来 24 小时降雨概率，下雨前自动推送通知 |
| 📱 **桌面小组件** | 不打开 App 也能一眼看到带伞提醒 |
| 📍 **自动定位** | GPS 定位获取当前位置天气，缓存有效期 1 小时 |
| 🎨 **自适应主题** | 雨天深蓝 / 晴天明亮，视觉自动切换 |
| 🔋 **低功耗后台** | 缓存优先 + 按需刷新，省电省流量 |
| 🔒 **隐私安全** | 不上传任何个人信息，完全本地运行 |

## 🏗 技术架构

```
lib/
├── main.dart              # 应用入口
├── app.dart               # MaterialApp + 路由
├── core/                  # 核心工具
├── logic/
│   └── rain_analyzer.dart # 降雨分析引擎
├── models/                # 数据模型
├── pages/                 # 页面（首页/设置/权限）
├── services/
│   ├── weather_service.dart      # 天气服务（统一入口）
│   ├── open_meteo_provider.dart  # Open-Meteo API 实现
│   ├── location_service.dart     # GPS 定位服务
│   ├── notification_service.dart # 本地通知服务
│   └── widget_service.dart       # 桌面小组件服务
├── storage/               # 本地缓存存储
├── theme/                 # 主题系统（雨天/晴天自适应）
└── widgets/               # 可复用组件
```

### 技术栈

- **框架**: Flutter 3.x + Dart
- **天气 API**: [Open-Meteo](https://open-meteo.com/)（免费、无需 API Key）
- **定位**: [geolocator](https://pub.dev/packages/geolocator)
- **通知**: [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications)
- **平台**: Android（支持桌面小组件）

### 天气分析逻辑

`RainAnalyzer` 分析 Open-Meteo 返回的未来 24 小时逐小时数据：

1. 过滤已过去的小时，只保留未来时段
2. 筛选高降雨概率（≥50%）的小时
3. 计算降雨强度（轻度/中度/重度）和持续时间
4. 生成用户友好的提示文案（"X小时后开始降雨，预计持续Y小时"）
5. 无降雨场景根据天气码进一步分类为晴天/多云/阴天

## 🚀 快速开始

### 环境要求

- Flutter SDK ≥ 3.12
- Android Studio / VS Code
- Android 设备或模拟器 (API 24+)

### 运行

```bash
cd umbrella_reminder
flutter pub get
flutter run
```

### 构建 APK

```bash
flutter build apk --release
```

## 📄 权限说明

| 权限 | 用途 |
|------|------|
| 定位 | 获取当前位置天气信息。缓存有效期 1 小时 |
| 通知 | 降雨前推送带伞提醒。仅在检测到降雨时发送 |
| 网络 | 访问 Open-Meteo 天气 API |

## 📝 License

MIT License

---

**Made with ☂️**
