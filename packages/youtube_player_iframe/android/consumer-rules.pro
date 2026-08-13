# The WebView external API is intentionally resolved at runtime so this plugin
# can keep using the Dart package's native implementation without coupling its
# Gradle build to another Flutter plugin project.
-keep class io.flutter.plugins.webviewflutter.WebViewFlutterAndroidExternalApi { *; }
