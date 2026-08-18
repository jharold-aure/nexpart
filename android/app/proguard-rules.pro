# Keep Flutter classes
-keep class io.flutter.** { *; }
-dontwarn io.flutter.embedding.**

# OkHttp / Okio (used by Dio, Retrofit, http)
-keep class okhttp3.** { *; }
-dontwarn okhttp3.**
-keep class okio.** { *; }
-dontwarn okio.**

# Retrofit (if you use it)
-keep class retrofit2.** { *; }
-dontwarn retrofit2.**

# Gson / JSON parsing (if you use it)
-keep class com.google.gson.** { *; }
-dontwarn com.google.gson.**

# Keep model classes with SerializedName annotations
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
