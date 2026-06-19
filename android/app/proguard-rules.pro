# Flutter Engine
-keep class io.flutter.** { *; }
-keep class com.umbrella.umbrella_reminder.** { *; }

# geolocator
-keep class com.baseflow.geolocator.** { *; }

# flutter_local_notifications
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# path_provider
-keep class com.baseflow.flutter.plugin.geolocator.** { *; }

# desugar
-keep class com.android.tools.** { *; }

# Kotlin
-keep class kotlin.** { *; }
-dontwarn kotlin.**

# Keep widget provider (critical)
-keep class com.umbrella.umbrella_reminder.UmbrellaWidgetProvider { *; }

# General
-keepattributes Signature
-keepattributes *Annotation*
-keep class * extends android.appwidget.AppWidgetProvider { *; }

# Ignore missing Google Play Core (not used, Flutter internal refs)
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**
