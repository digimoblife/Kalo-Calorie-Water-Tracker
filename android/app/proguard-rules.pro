# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Preserve annotations and signatures for reflection
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes EnclosingMethod

# Desugaring / Java 8 support
-dontwarn java.lang.invoke.**
-dontwarn com.android.tools.r8.**

# Flutter Local Notifications
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# SharedPreferences / DataStore
-keep class androidx.datastore.** { *; }
-keep class androidx.preference.** { *; }

# Play Core (deferred components optional dependency in Flutter)
-dontwarn com.google.android.play.core.**

# OkHttp & Okio (used by network clients)
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn javax.annotation.**
-dontwarn org.conscrypt.**
