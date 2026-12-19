# R8 cannot see JNI entry points: native code looks these up by name at runtime.
# Without these rules release builds strip/rename the Sink callbacks, so
# GetMethodID("onEntry") fails and TAR extraction always errors out.
-keep class dev.zstify.app.engine.NativeZstd { *; }
-keep interface dev.zstify.app.engine.NativeZstd$Sink { *; }
-keep class * implements dev.zstify.app.engine.NativeZstd$Sink { *; }

# zstd-jni (used for streaming preview / inspection) binds its native methods
# by name as well.
-keep class com.github.luben.zstd.** { *; }
-keepclasseswithmembernames class * {
    native <methods>;
}
