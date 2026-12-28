import 'package:flutter/material.dart';

/// Pembangun satu sel tanggal pada kalender bulanan.
typedef PembangunSelHari = Widget Function(
  BuildContext context,
  DateTime hari, {
  required bool terpilih,
  required bool luarBulan,
  required bool hariIni,
});

/// Kalender bulanan ringan dengan geser horizontal per bulan.
///
/// Dibuat khusus untuk OrmaKta agar geser bulan terasa mulus di perangkat
/// kelas bawah: setiap halaman bulan hanya berisi 5–6 baris sel sederhana,
/// halaman tetangga sudah disiapkan lebih dulu, dan pergantian bulan tidak
/// membangun ulang seluruh beranda.
class KalenderBulanan extends StatefulWidget {
  const KalenderBulanan({
    super.key,
    required this.bulanAwal,
    required this.bulanAkhir,
    required this.fokus,
    required this.terpilih,
    required this.pembangunSel,
    required this.pembangunNamaHari,
    required this.onHariDipilih,
    required this.onBulanBerubah,
    this.tinggiBaris = 46,
    this.tinggiNamaHari = 26,
    this.durasiAnimasi = const Duration(milliseconds: 220),
    this.kurva = Curves.easeOutCubic,
  });

  /// Bulan pertama yang bisa ditampilkan (tanggal 1).
  final DateTime bulanAwal;

  /// Bulan terakhir yang bisa ditampilkan (tanggal 1).
  final DateTime bulanAkhir;

  /// Bulan yang sedang ditampilkan.
  final DateTime fokus;

  /// Tanggal yang dipilih (disorot).
  final DateTime? terpilih;

  final PembangunSelHari pembangunSel;

  /// Pembangun label nama hari untuk kolom 0 (Minggu) sampai 6 (Sabtu).
  final Widget Function(BuildContext context, int kolom) pembangunNamaHari;

  final ValueChanged<DateTime> onHariDipilih;

  /// Dipanggil setelah pengguna selesai menggeser atau memilih bulan lain.
  final ValueChanged<DateTime> onBulanBerubah;

  final double tinggiBaris;
  final double tinggiNamaHari;
  final Duration durasiAnimasi;
  final Curve kurva;

  @override
  State<KalenderBulanan> createState() => _KalenderBulananState();
}

class _KalenderBulananState extends State<KalenderBulanan> {
  late final PageController _pengendali;
  late final int _jumlahBulan;
  late int _halaman;
  late DateTime _bulanTampil;
  late final ValueNotifier<double> _tinggiHalaman;

  /// Halaman tujuan saat berpindah karena aksi dari luar (tombol Hari Ini,
  /// kalender tahunan/Hijriah, atau mengetuk tanggal bulan sebelah).
  int? _tujuanLuar;

  int _indeksBulan(DateTime t) =>
      (t.year - widget.bulanAwal.year) * 12 +
      (t.month - widget.bulanAwal.month);

  DateTime _bulanDariIndeks(int indeks) =>
      DateTime(widget.bulanAwal.year, widget.bulanAwal.month + indeks, 1);

  double _tinggiBulan(DateTime bulan) {
    final jumlahHari = DateTime(bulan.year, bulan.month + 1, 0).day;
    // Kolom dimulai hari Minggu: Minggu (7) -> 0, Senin (1) -> 1, dst.
    final offsetAwal = DateTime(bulan.year, bulan.month, 1).weekday % 7;
    final baris = ((offsetAwal + jumlahHari) / 7).ceil();
    return widget.tinggiNamaHari + baris * widget.tinggiBaris;
  }

  @override
  void initState() {
    super.initState();
    _jumlahBulan = _indeksBulan(widget.bulanAkhir) + 1;
    _halaman = _indeksBulan(widget.fokus).clamp(0, _jumlahBulan - 1);
    _bulanTampil = _bulanDariIndeks(_halaman);
    _pengendali = PageController(initialPage: _halaman);
    _tinggiHalaman = ValueNotifier(_tinggiBulan(_bulanTampil));
  }

  @override
  void didUpdateWidget(KalenderBulanan oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.tinggiBaris != oldWidget.tinggiBaris ||
        widget.tinggiNamaHari != oldWidget.tinggiNamaHari) {
      _tinggiHalaman.value = _tinggiBulan(_bulanTampil);
    }

    final tujuan = _indeksBulan(widget.fokus).clamp(0, _jumlahBulan - 1);
    if (tujuan != _halaman && tujuan != _tujuanLuar) {
      _tujuanLuar = tujuan;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_pengendali.hasClients) return;
        final sekarang = _pengendali.page?.round() ?? _halaman;
        if ((tujuan - sekarang).abs() > 1) {
          // Lompat dekat tujuan dulu agar tidak melewati puluhan halaman.
          _pengendali.jumpToPage(tujuan > sekarang ? tujuan - 1 : tujuan + 1);
        }
        _pengendali
            .animateToPage(
              tujuan,
              duration: widget.durasiAnimasi,
              curve: widget.kurva,
            )
            .whenComplete(() {
              if (mounted && _tujuanLuar == tujuan) _tujuanLuar = null;
            });
      });
    }
  }

  @override
  void dispose() {
    _pengendali.dispose();
    _tinggiHalaman.dispose();
    super.dispose();
  }

  void _halamanBerubah(int indeks) {
    _halaman = indeks;
    final bulan = _bulanDariIndeks(indeks);
    _bulanTampil = bulan;
    _tinggiHalaman.value = _tinggiBulan(bulan);

    // Saat lompat jauh, abaikan halaman perantara; beri tahu bulan tujuan.
    final tujuan = _tujuanLuar;
    if (tujuan != null && indeks != tujuan) return;
    if (tujuan != null) _tujuanLuar = null;
    widget.onBulanBerubah(bulan);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: _tinggiHalaman,
      builder: (context, tinggi, _) {
        // Tinggi langsung menyesuaikan tanpa AnimatedSize: animasi tinggi
        // memaksa seluruh halaman di-layout ulang tiap frame saat geseran
        // masih berjalan, yang membuat geser bulan tersendat.
        return SizedBox(
          height: tinggi,
          child: PageView.builder(
            controller: _pengendali,
            physics: const PageScrollPhysics(),
            // Halaman bulan sebelum & sesudahnya ikut disiapkan sehingga
            // geseran pertama langsung mulus.
            allowImplicitScrolling: true,
            itemCount: _jumlahBulan,
            onPageChanged: _halamanBerubah,
            itemBuilder: (context, indeks) => _bulanWidget(indeks),
          ),
        );
      },
    );
  }

  Widget _bulanWidget(int indeks) {
    final bulan = _bulanDariIndeks(indeks);
    final jumlahHari = DateTime(bulan.year, bulan.month + 1, 0).day;
    final offsetAwal = DateTime(bulan.year, bulan.month, 1).weekday % 7;
    final jumlahBaris = ((offsetAwal + jumlahHari) / 7).ceil();

    final sekarang = DateTime.now();
    final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
    final terpilih = widget.terpilih;

    return Column(
      children: [
        SizedBox(
          height: widget.tinggiNamaHari,
          child: Row(
            children: [
              for (int kolom = 0; kolom < 7; kolom++)
                Expanded(child: _namaHari(kolom)),
            ],
          ),
        ),
        Expanded(
          child: Column(
            children: [
              for (int baris = 0; baris < jumlahBaris; baris++)
                Expanded(
                  child: Row(
                    children: [
                      for (int kolom = 0; kolom < 7; kolom++)
                        Expanded(
                          child: _sel(
                            DateTime(
                              bulan.year,
                              bulan.month,
                              1 - offsetAwal + baris * 7 + kolom,
                            ),
                            bulan: bulan,
                            hariIni: hariIni,
                            terpilih: terpilih,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _namaHari(int kolom) => widget.pembangunNamaHari(context, kolom);

  Widget _sel(
    DateTime hari, {
    required DateTime bulan,
    required DateTime hariIni,
    required DateTime? terpilih,
  }) {
    final dipilih = terpilih != null && _samaHari(terpilih, hari);
    final iniHariIni = _samaHari(hariIni, hari);
    final luarBulan = !dipilih && !iniHariIni && hari.month != bulan.month;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => widget.onHariDipilih(hari),
      child: widget.pembangunSel(
        context,
        hari,
        terpilih: dipilih,
        luarBulan: luarBulan,
        hariIni: iniHariIni,
      ),
    );
  }

  static bool _samaHari(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
