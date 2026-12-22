import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'tentang_aplikasi.dart';

/// Repositori GitHub tempat rilis APK OrmaKta diunggah.
const String repoPembaruan = 'widyanurdiana01-cell/kalender_kemahasiswaan';

const String _alamatRilisTerbaru =
    'https://api.github.com/repos/$repoPembaruan/releases/latest';
const String _kunciDiabaikan = 'pembaruan_diabaikan_v1';

/// Informasi pembaruan yang tersedia di GitHub Releases.
class PembaruanInfo {
  const PembaruanInfo({
    required this.versi,
    required this.tag,
    required this.catatan,
    required this.urlHalaman,
    required this.urlUnduh,
  });

  /// Versi tanpa awalan "v", misalnya `1.2.0`.
  final String versi;
  final String tag;

  /// Catatan rilis dari GitHub (bisa kosong).
  final String catatan;

  /// Halaman rilis di GitHub.
  final String urlHalaman;

  /// Tautan berkas APK (arm64 bila ada), atau halaman rilis bila tidak ada.
  final String urlUnduh;
}

/// Membandingkan dua versi semantik (`1.2.0` vs `1.10.3`).
/// Mengembalikan > 0 jika [a] lebih baru dari [b].
int bandingkanVersi(String a, String b) {
  List<int> urai(String v) {
    final inti = v.split('+').first.split('-').first;
    return inti
        .split('.')
        .map(
          (bagian) =>
              int.tryParse(bagian.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
        )
        .toList();
  }

  final va = urai(a);
  final vb = urai(b);
  final panjang = va.length > vb.length ? va.length : vb.length;
  for (var i = 0; i < panjang; i++) {
    final x = i < va.length ? va[i] : 0;
    final y = i < vb.length ? vb[i] : 0;
    if (x != y) return x.compareTo(y);
  }
  return 0;
}

/// Memeriksa rilis terbaru di GitHub. Mengembalikan `null` bila tidak ada
/// pembaruan, offline, atau repositori belum memiliki rilis.
Future<PembaruanInfo?> periksaPembaruanTersedia({http.Client? klien}) async {
  final http.Client pemilik = klien ?? http.Client();
  try {
    final respons = await pemilik
        .get(
          Uri.parse(_alamatRilisTerbaru),
          headers: const {
            'Accept': 'application/vnd.github+json',
            'User-Agent': 'OrmaKta',
          },
        )
        .timeout(const Duration(seconds: 10));
    if (respons.statusCode != 200) return null;

    final data = jsonDecode(respons.body);
    if (data is! Map<String, dynamic>) return null;
    if (data['draft'] == true || data['prerelease'] == true) return null;

    final tag = (data['tag_name'] ?? data['name'] ?? '').toString().trim();
    final versi = tag.replaceFirst(RegExp(r'^[vV]'), '');
    if (versi.isEmpty) return null;
    if (bandingkanVersi(versi, versiAplikasi) <= 0) return null;

    final halaman = (data['html_url'] ?? '').toString();
    String? urlApk;
    final aset = data['assets'];
    if (aset is List) {
      final daftarApk = <Map<String, dynamic>>[
        for (final item in aset)
          if (item is Map<String, dynamic> &&
              (item['name'] ?? '').toString().toLowerCase().endsWith('.apk'))
            item,
      ];
      // Utamakan APK untuk HP Android modern (arm64-v8a).
      for (final item in daftarApk) {
        final nama = (item['name'] ?? '').toString().toLowerCase();
        if (nama.contains('arm64') || nama.contains('v8a')) {
          urlApk = (item['browser_download_url'] ?? '').toString();
          break;
        }
      }
      urlApk ??= (daftarApk.isNotEmpty
          ? (daftarApk.first['browser_download_url'] ?? '').toString()
          : '');
      if (urlApk.isEmpty) urlApk = null;
    }

    return PembaruanInfo(
      versi: versi,
      tag: tag,
      catatan: (data['body'] ?? '').toString().trim(),
      urlHalaman: halaman,
      urlUnduh: urlApk ?? (halaman.isNotEmpty ? halaman : _halamanRilis()),
    );
  } catch (_) {
    return null;
  } finally {
    if (klien == null) pemilik.close();
  }
}

String _halamanRilis() => 'https://github.com/$repoPembaruan/releases';

/// Apakah pengguna sudah memilih "Nanti" untuk versi ini.
Future<bool> pembaruanDiabaikan(String versi) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(_kunciDiabaikan) == versi;
}

/// Menyimpan versi yang ditunda agar tidak ditanyakan berulang kali.
Future<void> abaikanPembaruan(String versi) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_kunciDiabaikan, versi);
}
