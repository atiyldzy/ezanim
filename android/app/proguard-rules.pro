# ── Flutter Standard Proguard Rules ──────────────────────────────────────────
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# ── Play Core / Deferred Components ─────────────────────────────────────────
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**

# ── Flutter Local Notifications ─────────────────────────────────────────────
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keepclassmembers class com.dexterous.flutterlocalnotifications.** { *; }
-dontwarn com.dexterous.flutterlocalnotifications.**

# ── Home Widget / WidgetKit & Android Entrypoints ───────────────────────────
-keep class es.antonborri.home_widget.** { *; }
-keep class com.ezanim.islami.MainActivity { *; }
-keep class com.ezanim.islami.EzanimAppWidget { *; }
-keep class * extends android.appwidget.AppWidgetProvider { *; }
-keep class * extends android.app.Service { *; }
-keep class * extends android.content.BroadcastReceiver { *; }

# ── Google Mobile Ads / Play Services ───────────────────────────────────────
-keep class com.google.android.gms.ads.** { *; }
-keepclassmembers class com.google.android.gms.ads.** { *; }
-dontwarn com.google.android.gms.ads.**

# ── Just Audio / Audio Service / ExoPlayer ───────────────────────────────────
-keep class com.ryanheise.just_audio.** { *; }
-keep class com.ryanheise.audioservice.** { *; }
-dontwarn com.google.android.exoplayer2.**
-dontwarn androidx.media3.**

# ── Hive & Serialization Models ─────────────────────────────────────────────
-keep class io.hive.** { *; }
-keepclassmembers class * extends io.hive.HiveObject { *; }
-keep @interface io.hive.** { *; }

# ── Supabase & PostgREST / JSON Serialization ───────────────────────────────
-dontwarn io.supabase.**
-dontwarn com.google.gson.**
-keepattributes Signature, InnerClasses, EnclosingMethod
-keepattributes *Annotation*
