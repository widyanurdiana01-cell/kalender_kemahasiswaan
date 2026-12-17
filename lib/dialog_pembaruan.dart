import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'layanan_pembaruan.dart';
import 'pengaturan_warna.dart';
import 'tentang_aplikasi.dart';

/// Menampilkan dialog pemberitahuan pembaruan.
/// Mengembalikan `true` bila pengguna menekan "Perbarui Sekarang".
Future<bool> tampilkanDialogPembaruan(
  BuildContext context,
  PengaturanWarna tema,
  PembaruanInfo info,
) async {
  final hasil = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _DialogPembaruan(tema: tema, info: info),
  );
  return hasil == true;
}

class _DialogPembaruan extends StatefulWidget {
  const _DialogPembaruan({required this.tema, required this.info});

  final PengaturanWarna tema;
  final PembaruanInfo info;

  @override
  State<_DialogPembaruan> createState() => _DialogPembaruanState();
}

class _DialogPembaruanState extends State<_DialogPembaruan> {
  bool _membuka = false;

  Future<void> _perbarui() async {
    if (_membuka) return;
    setState(() => _membuka = true);
    final url = Uri.tryParse(widget.info.urlUnduh);
    var berhasil = false;
    if (url != null) {
      try {
        berhasil = await launchUrl(url, mode: LaunchMode.externalApplication);
      } catch (_) {
        berhasil = false;
      }
    }
    if (!mounted) return;
    setState(() => _membuka = false);
    if (berhasil) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka tautan pembaruan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = widget.tema;
    final info = widget.info;
    final catatan = info.catatan.isEmpty
        ? 'Versi terbaru OrmaKta sudah tersedia.'
        : info.catatan;

    return AlertDialog(
      backgroundColor: tema.kartu,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: tema.garis),
      ),
      icon: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [tema.aksen, tema.aksenGelap],
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(Icons.system_update_rounded, color: tema.diAksen, size: 28),
      ),
      title: Text(
        'Pembaruan Tersedia',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: tema.teks,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Versi ${info.versi} sudah tersedia. Anda memakai v$versiAplikasi.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: tema.teksLembut,
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 160),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tema.isian,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: tema.garis),
            ),
            child: SingleChildScrollView(
              child: Text(
                catatan,
                style: TextStyle(
                  color: tema.teksRedup,
                  fontSize: 11.5,
                  height: 1.45,
                ),
              ),
            ),
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: _membuka ? null : () => Navigator.pop(context, false),
          child: Text('Nanti', style: TextStyle(color: tema.teksRedup)),
        ),
        FilledButton.icon(
          onPressed: _membuka ? null : _perbarui,
          style: FilledButton.styleFrom(
            backgroundColor: tema.aksen,
            foregroundColor: tema.diAksen,
          ),
          icon: _membuka
              ? SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: tema.diAksen,
                  ),
                )
              : const Icon(Icons.download_rounded, size: 18),
          label: const Text('Perbarui Sekarang'),
        ),
      ],
    );
  }
}
