# ============================================================
# Flutter Secure Storage - OBLIGATORIO para evitar crash al inicio
# ============================================================
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-keepnames class com.it_nomads.fluttersecurestorage.** { *; }
-dontwarn com.it_nomads.fluttersecurestorage.**

# ============================================================
# Firebase
# ============================================================
-keep class com.google.firebase.** { *; }
-keepnames class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

-keep class com.google.android.gms.** { *; }
-keepnames class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# ============================================================
# Flutter - clases de embedding
# ============================================================
-keep class io.flutter.** { *; }
-keepnames class io.flutter.** { *; }
-dontwarn io.flutter.**

# ============================================================
# Android Keystore / Crypto - necesario para flutter_secure_storage
# ============================================================
-keep class javax.crypto.** { *; }
-keep class java.security.** { *; }

# ============================================================
# General - mantener clases con anotaciones de serialización
# ============================================================
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes SourceFile,LineNumberTable
