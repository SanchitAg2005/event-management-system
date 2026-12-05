# Google ML Kit - Keep core classes and internal components
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**

# If using specific APIs, ensure internal paths are kept
-keep class com.google.mlkit.common.** { *; }
-keep class com.google.mlkit.vision.barcode.** { *; }
-keep class com.google.mlkit.vision.barcode.internal.** { *; }

# If using Google Play Services ML Kit
-keep class com.google.android.gms.internal.mlkit_vision_barcode.** { *; }
-keep class com.google.android.gms.internal.mlkit_code_scanner.** { *; }
