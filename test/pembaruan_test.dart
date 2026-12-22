import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:kalender_kemahasiswaan/layanan_pembaruan.dart';
import 'package:kalender_kemahasiswaan/tentang_aplikasi.dart';

void main() {
  test('bandingkanVersi mengurutkan versi dengan benar', () {
    expect(bandingkanVersi('1.2.0', '1.1.0'), greaterThan(0));
    expect(bandingkanVersi('1.10.0', '1.9.9'), greaterThan(0));
    expect(bandingkanVersi('1.1.0', '1.1.0'), 0);
    expect(bandingkanVersi('1.0.9', '1.1.0'), lessThan(0));
    expect(bandingkanVersi('2.0', '1.9.9'), greaterThan(0));
  });

  test('rilis lebih baru menghasilkan info pembaruan dan APK arm64', () async {
    final klien = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'tag_name': 'v2.0.0',
          'html_url':
              'https://github.com/widyanurdiana01-cell/kalender_kemahasiswaan/releases/tag/v2.0.0',
          'body': 'Catatan rilis baru',
          'draft': false,
          'prerelease': false,
          'assets': [
            {
              'name': 'app-armeabi-v7a-release.apk',
              'browser_download_url': 'https://example.test/v7a.apk',
            },
            {
              'name': 'app-arm64-v8a-release.apk',
              'browser_download_url': 'https://example.test/arm64.apk',
            },
          ],
        }),
        200,
      );
    });

    final info = await periksaPembaruanTersedia(klien: klien);
    expect(info, isNotNull);
    expect(info!.versi, '2.0.0');
    expect(info.urlUnduh, 'https://example.test/arm64.apk');
    expect(info.catatan, 'Catatan rilis baru');
  });

  test('versi sama atau lebih lama tidak memicu pembaruan', () async {
    final klien = MockClient((request) async {
      return http.Response(
        jsonEncode({'tag_name': 'v$versiAplikasi', 'assets': []}),
        200,
      );
    });
    expect(await periksaPembaruanTersedia(klien: klien), isNull);
  });

  test('respons gagal atau offline tidak menimbulkan error', () async {
    final klien = MockClient((request) async => http.Response('', 404));
    expect(await periksaPembaruanTersedia(klien: klien), isNull);
    final klienError = MockClient(
      (request) async => throw Exception('offline'),
    );
    expect(await periksaPembaruanTersedia(klien: klienError), isNull);
  });
}
