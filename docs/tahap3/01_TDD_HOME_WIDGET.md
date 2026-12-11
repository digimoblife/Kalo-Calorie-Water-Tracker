# 📱 Technical Design Document (TDD): Android AppWidget Implementation

**Target Package:** `home_widget: ^0.7.0`  
**Platform:** Android Native (XML RemoteViews & AppWidgetProvider)  
**Module:** `core/services/home_widget_service.dart`  

---

## 1. 🤖 Android Native Configuration

### 1.1 `android/app/src/main/AndroidManifest.xml`
Add the AppWidget receiver definitions inside `<application>`:

```xml
<application ...>
    <!-- Kalo Small Widget (2x2) -->
    <receiver
        android:name=".KaloSmallWidgetProvider"
        android:exported="true">
        <intent-filter>
            <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
        </intent-filter>
        <meta-data
            android:name="android.appwidget.provider"
            android:resource="@xml/kalo_widget_small_info" />
    </receiver>

    <!-- Kalo Medium Widget (4x2) -->
    <receiver
        android:name=".KaloMediumWidgetProvider"
        android:exported="true">
        <intent-filter>
            <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
        </intent-filter>
        <meta-data
            android:name="android.appwidget.provider"
            android:resource="@xml/kalo_widget_medium_info" />
    </receiver>
</application>
```

### 1.2 Widget Metadata (`android/app/src/main/res/xml/`)

#### `kalo_widget_small_info.xml`
```xml
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
    android:minWidth="110dp"
    android:minHeight="110dp"
    android:targetCellWidth="2"
    android:targetCellHeight="2"
    android:updatePeriodMillis="1800000"
    android:initialLayout="@layout/kalo_widget_small"
    android:description="@string/widget_small_description"
    android:previewImage="@drawable/widget_preview_small"
    android:resizeMode="none"
    android:widgetCategory="home_screen" />
```

#### `kalo_widget_medium_info.xml`
```xml
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
    android:minWidth="250dp"
    android:minHeight="110dp"
    android:targetCellWidth="4"
    android:targetCellHeight="2"
    android:updatePeriodMillis="1800000"
    android:initialLayout="@layout/kalo_widget_medium"
    android:description="@string/widget_medium_description"
    android:previewImage="@drawable/widget_preview_medium"
    android:resizeMode="horizontal|vertical"
    android:widgetCategory="home_screen" />
```

---

## 2. 🎨 Kotlin Widget Provider Blueprint

`android/app/src/main/kotlin/com/digimob/kalo_app/KaloSmallWidgetProvider.kt`:

```kotlin
package com.digimob.kalo_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import es.antonborri.home_widget.HomeWidgetLaunchIntent

class KaloSmallWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: android.content.SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.kalo_widget_small).apply {
                val remaining = widgetData.getInt("calories_remaining", 2000)
                val streak = widgetData.getInt("current_streak", 0)

                setTextViewText(R.id.tv_calories_remaining, "$remaining")
                setTextViewText(R.id.tv_streak, "🔥 $streak")

                // Open App on widget click
                val pendingIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("kalo://app/add-food")
                )
                setOnClickPendingIntent(R.id.btn_quick_add, pendingIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
```

---

## 3. 🔄 Dart Service: `HomeWidgetService`

`lib/core/services/home_widget_service.dart`:

```dart
import 'package:home_widget/home_widget.dart';

class HomeWidgetService {
  static const String androidSmallWidget = 'KaloSmallWidgetProvider';
  static const String androidMediumWidget = 'KaloMediumWidgetProvider';

  static Future<void> syncWidgetData({
    required int remainingCalories,
    required int consumedCalories,
    required int targetCalories,
    required int burnedCalories,
    required int currentStreak,
    required int waterCurrentMl,
    required int waterTargetMl,
  }) async {
    await HomeWidget.saveWidgetData<int>('calories_remaining', remainingCalories);
    await HomeWidget.saveWidgetData<int>('calories_consumed', consumedCalories);
    await HomeWidget.saveWidgetData<int>('calories_target', targetCalories);
    await HomeWidget.saveWidgetData<int>('calories_burned', burnedCalories);
    await HomeWidget.saveWidgetData<int>('current_streak', currentStreak);
    await HomeWidget.saveWidgetData<int>('water_current', waterCurrentMl);
    await HomeWidget.saveWidgetData<int>('water_target', waterTargetMl);

    await HomeWidget.updateWidget(name: androidSmallWidget);
    await HomeWidget.updateWidget(name: androidMediumWidget);
  }
}
```
