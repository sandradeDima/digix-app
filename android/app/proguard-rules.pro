# Keep Google Error Prone annotations
-keep class com.google.errorprone.annotations.** { *; }
-dontwarn com.google.errorprone.annotations.**

# Keep javax annotations
-keep class javax.annotation.** { *; }
-dontwarn javax.annotation.**

# Keep Tink crypto classes
-keep class com.google.crypto.tink.** { *; }
-dontwarn com.google.crypto.tink.**

# Keep Guava classes
-keep class com.google.common.** { *; }
-dontwarn com.google.common.**

# Keep SLF4J
-keep class org.slf4j.** { *; }
-dontwarn org.slf4j.** 