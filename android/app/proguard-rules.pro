# Coinpath release (R8) rules. Flutter and its plugins ship their own consumer rules;
# these only cover what the shrinker would otherwise warn about.

# Flutter references Play Core for deferred components, which this app does not use.
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**

# Keep line numbers so crash stack traces from Play Console stay readable.
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
