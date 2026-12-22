import 'dart:io' show Platform;

/// `flutter test` menyetel variabel lingkungan `FLUTTER_TEST=true`.
bool get sedangDites => Platform.environment['FLUTTER_TEST'] == 'true';
