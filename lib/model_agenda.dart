class AgendaAcara {
  String id;
  String judul;
  String deskripsi;
  DateTime waktu;
  DateTime? waktuSelesai;

  /// Hari terakhir kegiatan (tanggal saja). `null` berarti kegiatan hanya
  /// berlangsung satu hari, yaitu sama dengan [waktu].
  DateTime? tanggalSelesai;

  String lokasi;
  String ormawaId;

  AgendaAcara({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.waktu,
    required this.lokasi,
    required this.ormawaId,
    this.waktuSelesai,
    DateTime? tanggalSelesai,
  }) : tanggalSelesai = tanggalSelesai == null
           ? null
           : _tanggalSaja(tanggalSelesai);

  bool get sepanjangHari => waktuSelesai == null;

  String get jamMulaiTeks => _formatJam(waktu);

  String get jamSelesaiTeks =>
      waktuSelesai == null ? '' : _formatJam(waktuSelesai!);

  /// Contoh: "08.00–10.00" atau "Seharian".
  String get rentangWaktuTeks =>
      sepanjangHari ? 'Seharian' : '$jamMulaiTeks–$jamSelesaiTeks';

  /// Label ringkas untuk lencana pada kartu agenda. Kegiatan lebih dari satu
  /// hari ditampilkan sebagai jumlah hari agar tidak tertukar dengan jam.
  String get labelWaktuRingkas =>
      beberapaHari ? '$jumlahHari hari' : rentangWaktuTeks;

  static String _formatJam(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}.'
      '${t.minute.toString().padLeft(2, '0')}';

  static DateTime _tanggalSaja(DateTime t) => DateTime(t.year, t.month, t.day);

  /// Tanggal mulai tanpa jam.
  DateTime get tanggalMulai => _tanggalSaja(waktu);

  /// Tanggal berakhir tanpa jam. Tidak pernah sebelum [tanggalMulai].
  DateTime get hariTerakhir {
    final akhir = tanggalSelesai == null
        ? tanggalMulai
        : _tanggalSaja(tanggalSelesai!);
    return akhir.isBefore(tanggalMulai) ? tanggalMulai : akhir;
  }

  bool get beberapaHari => hariTerakhir.isAfter(tanggalMulai);

  /// Jumlah hari pelaksanaan, minimal 1.
  int get jumlahHari => hariTerakhir.difference(tanggalMulai).inDays + 1;

  /// Apakah kegiatan berlangsung pada [hari] (termasuk hari di tengah rentang).
  bool mencakupHari(DateTime hari) {
    final tgl = _tanggalSaja(hari);
    return !tgl.isBefore(tanggalMulai) && !tgl.isAfter(hariTerakhir);
  }

  /// Hari ke berapa dari kegiatan pada [hari], misalnya 2 untuk hari kedua.
  int? nomorHari(DateTime hari) {
    if (!mencakupHari(hari)) return null;
    return _tanggalSaja(hari).difference(tanggalMulai).inDays + 1;
  }

  /// Semua tanggal yang dilalui kegiatan. Dipakai untuk menandai kalender.
  Iterable<DateTime> get hariDilalui sync* {
    final akhir = hariTerakhir;
    for (
      var hari = tanggalMulai;
      !hari.isAfter(akhir);
      hari = DateTime(hari.year, hari.month, hari.day + 1)
    ) {
      yield hari;
    }
  }

  /// Tanggal tanpa jam dalam format `yyyy-MM-dd`.
  ///
  /// Disimpan sebagai tanggal saja agar semua perangkat menampilkan tanggal
  /// yang sama, terlepas dari zona waktu masing-masing.
  static String formatTanggalIso(DateTime t) {
    final bulan = t.month.toString().padLeft(2, '0');
    final hari = t.day.toString().padLeft(2, '0');
    return '${t.year.toString().padLeft(4, '0')}-$bulan-$hari';
  }

  /// Tanggal mulai dalam format `yyyy-MM-dd` (kolom `tanggal` di Supabase).
  String get tanggalIso => formatTanggalIso(tanggalMulai);

  /// Tanggal berakhir dalam format `yyyy-MM-dd`.
  String get tanggalSelesaiIso => formatTanggalIso(hariTerakhir);

  /// Penanda jam disimpan di akhir deskripsi agar tetap tersinkron lewat
  /// kolom yang sudah ada di Supabase tanpa mengubah skema database.
  /// Tanggal selesai memakai penanda tambahan sebelum penanda waktu, sehingga
  /// aplikasi versi lama tetap dapat membaca jamnya.
  static final RegExp _polaPenandaWaktu = RegExp(
    r'\s*\[\[waktu:(\d{2}):(\d{2})-(\d{2}):(\d{2})\]\]\s*$',
  );

  static final RegExp _polaPenandaSelesai = RegExp(
    r'\s*\[\[selesai:(\d{4})-(\d{2})-(\d{2})\]\]',
  );

  String get deskripsiTersimpan {
    final penanda = <String>[];
    if (beberapaHari) penanda.add('[[selesai:$tanggalSelesaiIso]]');
    if (waktuSelesai != null) {
      final mulai =
          '${waktu.hour.toString().padLeft(2, '0')}:'
          '${waktu.minute.toString().padLeft(2, '0')}';
      final selesai =
          '${waktuSelesai!.hour.toString().padLeft(2, '0')}:'
          '${waktuSelesai!.minute.toString().padLeft(2, '0')}';
      penanda.add('[[waktu:$mulai-$selesai]]');
    }
    if (penanda.isEmpty) return deskripsi;

    final isi = deskripsi.trimRight();
    return isi.isEmpty ? penanda.join('\n') : '$isi\n${penanda.join('\n')}';
  }

  Map<String, dynamic> kePeta() => {
    'id': id,
    'judul': judul,
    'deskripsi': deskripsiTersimpan,
    'tanggal': tanggalIso,
    'lokasi': lokasi,
    'ormawa': ormawaId,
  };

  static AgendaAcara? dariPeta(Map<String, dynamic> peta) {
    final id = peta['id'];
    final judul = peta['judul'];
    final tanggal = peta['tanggal'];
    if (id is! String || judul is! String || tanggal is! String) return null;

    final parsedTanggal = DateTime.tryParse(tanggal);
    if (parsedTanggal == null) return null;

    final tanggalMulai = _tanggalSaja(parsedTanggal);

    var deskripsi = peta['deskripsi'] is String
        ? peta['deskripsi'] as String
        : '';

    // Tanggal selesai (opsional) dibaca lebih dulu agar penanda waktu di
    // akhir deskripsi tetap dapat dikenali.
    DateTime? tanggalSelesai;
    final cocokSelesai = _polaPenandaSelesai.firstMatch(deskripsi);
    if (cocokSelesai != null) {
      final akhir = DateTime.tryParse(
        '${cocokSelesai.group(1)}-${cocokSelesai.group(2)}-'
        '${cocokSelesai.group(3)}',
      );
      if (akhir != null && !akhir.isBefore(tanggalMulai)) {
        tanggalSelesai = _tanggalSaja(akhir);
      }
      deskripsi = deskripsi.replaceFirst(_polaPenandaSelesai, '').trimRight();
    }

    var waktu = tanggalMulai;
    DateTime? selesai;

    final cocok = _polaPenandaWaktu.firstMatch(deskripsi);
    if (cocok != null) {
      final jamMulai = int.tryParse(cocok.group(1)!);
      final menitMulai = int.tryParse(cocok.group(2)!);
      final jamSelesai = int.tryParse(cocok.group(3)!);
      final menitSelesai = int.tryParse(cocok.group(4)!);
      if (jamMulai != null &&
          menitMulai != null &&
          jamSelesai != null &&
          menitSelesai != null &&
          jamMulai < 24 &&
          jamSelesai < 24 &&
          menitMulai < 60 &&
          menitSelesai < 60) {
        waktu = DateTime(
          tanggalMulai.year,
          tanggalMulai.month,
          tanggalMulai.day,
          jamMulai,
          menitMulai,
        );
        final akhir = tanggalSelesai ?? tanggalMulai;
        selesai = DateTime(
          akhir.year,
          akhir.month,
          akhir.day,
          jamSelesai,
          menitSelesai,
        );
        deskripsi = deskripsi.replaceFirst(_polaPenandaWaktu, '').trimRight();
      }
    }

    final idOrmawa = peta['ormawa'];

    return AgendaAcara(
      id: id,
      judul: judul,
      deskripsi: deskripsi,
      waktu: waktu,
      waktuSelesai: selesai,
      tanggalSelesai: tanggalSelesai,
      lokasi: peta['lokasi'] is String ? peta['lokasi'] as String : '',
      ormawaId: idOrmawa is String && idOrmawa.isNotEmpty ? idOrmawa : 'senat',
    );
  }
}
