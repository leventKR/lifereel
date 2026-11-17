# WorkManager
-keep class androidx.work.** { *; }
-keep class * extends androidx.work.Worker { *; }
-keep class * extends androidx.work.ListenableWorker { *; }
-keep class * extends androidx.work.CoroutineWorker { *; }

# Room
-keep class * extends androidx.room.RoomDatabase {
    <init>();
    *;
}
-keep class androidx.work.impl.WorkDatabase_Impl {
    <init>();
    *;
}
-keepclassmembers class * extends androidx.room.RoomDatabase {
    *;
}
-dontwarn androidx.work.impl.WorkDatabase_Impl

# AndroidX Startup
-keep class androidx.startup.** { *; }

# Media3 Transformer & Effect
-keep class androidx.media3.** { *; }

# Lifereel Render & Workers
-keep class com.turtek.lifereel.render.** { *; }
-keep class com.turtek.lifereel.platform.** { *; }
