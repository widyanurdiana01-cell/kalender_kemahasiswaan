// Mendeteksi apakah kode sedang berjalan di dalam `flutter test`.
// Di web/desktop/mobile biasa nilainya selalu `false`.
export 'sedang_tes_stub.dart' if (dart.library.io) 'sedang_tes_io.dart';
