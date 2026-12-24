# Galla release (R8). Flutter's own rules are added by its Gradle plugin.

# ML Kit text recognition: Galla bundles only the Latin model; the other
# scripts' option classes are referenced but not shipped.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# Flutter deferred components (not used) reference Play Core.
-dontwarn com.google.android.play.core.**
