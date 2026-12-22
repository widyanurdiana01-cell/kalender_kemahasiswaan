import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'gaya_iphone.dart';
import 'pengaturan_warna.dart';
import 'sedang_tes.dart';

/// Satu tombol pada dock navigasi bawah.
class _TabDock {
  const _TabDock({
    required this.label,
    required this.ikon,
    required this.ikonAktif,
  });

  final String label;
  final IconData ikon;
  final IconData ikonAktif;
}

const List<_TabDock> _daftarTab = [
  _TabDock(
    label: 'Kalender',
    ikon: Icons.home_outlined,
    ikonAktif: Icons.home_rounded,
  ),
  _TabDock(
    label: 'Agenda',
    ikon: Icons.calendar_today_outlined,
    ikonAktif: Icons.calendar_today_rounded,
  ),
  _TabDock(
    label: 'Notifikasi',
    ikon: Icons.notifications_none_rounded,
    ikonAktif: Icons.notifications_rounded,
  ),
  _TabDock(
    label: 'Profil',
    ikon: Icons.person_outline_rounded,
    ikonAktif: Icons.person_rounded,
  ),
];

/// Warna khas tiap ikon dock (ala ikon aplikasi macOS). Tab Kalender memakai
/// warna aksen tema agar tetap mengikuti kustomisasi pengguna.
(Color, Color) _warnaTab(int indeks, PengaturanWarna tema) {
  return switch (indeks) {
    0 => (tema.aksen, tema.aksenGelap),
    1 => (const Color(0xFFF59E0B), const Color(0xFFC2410C)),
    2 => (const Color(0xFFFB7185), const Color(0xFFE11D48)),
    _ => (const Color(0xFF60A5FA), const Color(0xFF2563EB)),
  };
}

/// Dock navigasi bawah bergaya macOS: panel kaca terang yang melayang dengan
/// empat ikon berwarna seperti ikon aplikasi Dock. Semua ikon punya gerakan
/// cahaya yang menyapu bergantian serta mengambang halus sehingga terasa
/// hidup, tanpa ada yang menonjol keluar dari panel. Setiap ketukan memantul
/// dengan pegas.
class DockNavigasiBawah extends StatefulWidget {
  const DockNavigasiBawah({
    super.key,
    required this.tema,
    required this.indeksAktif,
    required this.onPilih,
    required this.onTambah,
  });

  final PengaturanWarna tema;
  final int indeksAktif;
  final ValueChanged<int> onPilih;
  final VoidCallback onTambah;

  static const double tinggiBar = 68;
  static const double ukuranTombol = 58;

  @override
  State<DockNavigasiBawah> createState() => _DockNavigasiBawahState();
}

class _DockNavigasiBawahState extends State<DockNavigasiBawah>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kilau;

  @override
  void initState() {
    super.initState();
    _kilau = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );
    // Saat dijalankan lewat `flutter test`, animasi berulang dimatikan agar
    // pumpAndSettle selesai; di aplikasi nyata gerakan cahaya selalu berjalan.
    if (!sedangDites) _kilau.repeat();
  }

  @override
  void dispose() {
    _kilau.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = widget.tema;
    final bawah = MediaQuery.viewPaddingOf(context).bottom;

    Widget itemTab(int indeks) {
      final jarak = (indeks - widget.indeksAktif).abs();
      // Magnifikasi Dock: ikon paling dekat terbesar, makin jauh makin kecil.
      final magnifikasi = switch (jarak) {
        0 => 1.07,
        1 => 1.02,
        _ => 1.0,
      };
      final (warna, warnaGelap) = _warnaTab(indeks, tema);
      return _ItemDock(
        tema: tema,
        tab: _daftarTab[indeks],
        indeks: indeks,
        aktif: jarak == 0,
        magnifikasi: magnifikasi,
        kilau: _kilau,
        animasiHidup: !sedangDites,
        warna: warna,
        warnaGelap: warnaGelap,
        onTap: () => widget.onPilih(indeks),
      );
    }

    return SizedBox(
      height: DockNavigasiBawah.tinggiBar + bawah + 12,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: 14,
            right: 14,
            bottom: bawah + 8,
            height: DockNavigasiBawah.tinggiBar,
            // Panel kaca statis diisolasi agar tidak ikut digambar ulang
            // setiap frame oleh animasi ikon di atasnya.
            child: RepaintBoundary(child: _LatarKacaDock(tema: tema)),
          ),
          Positioned(
            left: 14,
            right: 14,
            bottom: bawah + 8,
            height: DockNavigasiBawah.tinggiBar,
            child: Row(
              children: [
                Expanded(child: itemTab(0)),
                Expanded(child: itemTab(1)),
                const SizedBox(width: 66),
                Expanded(child: itemTab(2)),
                Expanded(child: itemTab(3)),
              ],
            ),
          ),
          Positioned(
            bottom:
                bawah +
                8 +
                DockNavigasiBawah.tinggiBar -
                DockNavigasiBawah.ukuranTombol / 2,
            child: Tooltip(
              message: 'Tambah agenda',
              child: TekanSkala(
                onTap: widget.onTambah,
                skala: 0.9,
                child: _TombolTambah(
                  tema: tema,
                  ukuran: DockNavigasiBawah.ukuranTombol,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Panel dock kaca bermotif macOS: gradien putih lembut, tepi berkilau, dan
/// bayangan dalam. Sengaja tanpa blur latar karena blur mahal untuk GPU HP
/// kelas menengah-bawah dan membuat animasi ikon tersendat.
class _LatarKacaDock extends StatelessWidget {
  const _LatarKacaDock({required this.tema});

  final PengaturanWarna tema;

  @override
  Widget build(BuildContext context) {
    final gelap = tema.gelap;
    final radius = BorderRadius.circular(30);
    final atas = gelap
        ? const Color(0xFF1F231E).withValues(alpha: 0.96)
        : Colors.white.withValues(alpha: 0.94);
    final bawahLatar = gelap
        ? const Color(0xFF151814).withValues(alpha: 0.96)
        : Colors.white.withValues(alpha: 0.80);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: tema.bayangan,
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: gelap
                ? Colors.black.withValues(alpha: 0.28)
                : const Color(0xFF3B2F1E).withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [atas, bawahLatar],
            ),
            borderRadius: radius,
            border: Border.all(
              color: gelap
                  ? Colors.white.withValues(alpha: 0.16)
                  : Colors.white.withValues(alpha: 0.92),
              width: 1.1,
            ),
          ),
          // Kilau kaca di bagian atas dock.
          child: Align(
            alignment: Alignment.topCenter,
            child: FractionallySizedBox(
              heightFactor: 0.44,
              child: Container(
                margin: const EdgeInsets.only(top: 1.1),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(29),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: gelap ? 0.10 : 0.55),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol tambah bundar di tengah dock.
class _TombolTambah extends StatelessWidget {
  const _TombolTambah({required this.tema, required this.ukuran});

  final PengaturanWarna tema;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(tema.aksen, Colors.white, 0.16)!,
            tema.aksen,
            tema.aksenGelap,
          ],
          stops: const [0.0, 0.45, 1.0],
        ),
        border: Border.all(color: tema.kartu, width: 3),
        boxShadow: [
          BoxShadow(
            color: tema.bayangan,
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: tema.aksen.withValues(alpha: 0.42),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(Icons.add_rounded, color: tema.diAksen, size: 30),
    );
  }
}

/// Satu ikon pada dock: kotak membulat berwarna seperti ikon aplikasi macOS,
/// dengan sapuan cahaya yang berjalan bergantian, ikon yang mengambang halus,
/// sorotan saat aktif, dan pantulan pegas saat diketuk.
class _ItemDock extends StatefulWidget {
  const _ItemDock({
    required this.tema,
    required this.tab,
    required this.indeks,
    required this.aktif,
    required this.magnifikasi,
    required this.kilau,
    required this.animasiHidup,
    required this.warna,
    required this.warnaGelap,
    required this.onTap,
  });

  final PengaturanWarna tema;
  final _TabDock tab;
  final int indeks;
  final bool aktif;
  final double magnifikasi;
  final Animation<double> kilau;
  final bool animasiHidup;
  final Color warna;
  final Color warnaGelap;
  final VoidCallback onTap;

  @override
  State<_ItemDock> createState() => _ItemDockState();
}

class _ItemDockState extends State<_ItemDock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pantul;
  late final Animation<double> _skalaPantul;
  late final Animation<double> _lompatPantul;
  bool _hover = false;

  @override
  void initState() {
    super.initState();
    _pantul = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _skalaPantul = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.24,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 28,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.24,
          end: 0.93,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 26,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 0.93,
          end: 1.08,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 24,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.08,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 22,
      ),
    ]).animate(_pantul);
    _lompatPantul = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: -9.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: -9.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 32,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: -3.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 18,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: -3.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 20,
      ),
    ]).animate(_pantul);
  }

  @override
  void dispose() {
    _pantul.dispose();
    super.dispose();
  }

  void _tanganiTap() {
    HapticFeedback.selectionClick();
    _pantul.forward(from: 0);
    widget.onTap();
  }

  /// Berkas cahaya miring yang menyapu kotak ikon dari kiri ke kanan.
  Widget _sapuanCahaya() {
    if (!widget.animasiHidup) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: widget.kilau,
      builder: (context, _) {
        final t = (widget.kilau.value + widget.indeks * 0.24) % 1.0;
        if (t > 0.42) return const SizedBox.shrink();
        final posisi = (t / 0.42) * 84 - 30;
        return Positioned(
          left: posisi,
          top: -16,
          bottom: -16,
          width: 14,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: 0.5,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.white.withValues(alpha: 0),
                      Colors.white.withValues(alpha: 0.55),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = widget.tema;
    final aktif = widget.aktif;
    final magnifikasi = _hover ? 1.1 : widget.magnifikasi;
    final warna = widget.warna;
    final warnaGelap = widget.warnaGelap;
    final warnaTerang = Color.lerp(warna, Colors.white, 0.38)!;
    final warnaLabel = aktif ? tema.aksenTeks : tema.teksRedup;

    Widget ikon = Icon(
      aktif ? widget.tab.ikonAktif : widget.tab.ikon,
      key: ValueKey(aktif),
      size: 21,
      color: Colors.white,
      shadows: [
        Shadow(
          color: Colors.black.withValues(alpha: 0.28),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ],
    );

    if (widget.animasiHidup) {
      ikon = AnimatedBuilder(
        animation: widget.kilau,
        builder: (context, child) {
          final fase =
              (widget.kilau.value + widget.indeks * 0.24) * 2 * math.pi;
          final naikTurun = math.sin(fase) * 1.3;
          final denyut = 1 + 0.04 * (0.5 + 0.5 * math.sin(fase * 2));
          return Transform.translate(
            offset: Offset(0, naikTurun),
            child: Transform.scale(scale: denyut, child: child),
          );
        },
        child: ikon,
      );
    }

    final kotakIkon = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [warnaTerang, warna, warnaGelap],
          stops: const [0.0, 0.48, 1.0],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: aktif ? 0.72 : 0.38),
          width: aktif ? 1.4 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: warna.withValues(alpha: aktif ? 0.58 : 0.30),
            blurRadius: aktif ? 15 : 9,
            spreadRadius: aktif ? 0.5 : 0,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: tema.gelap ? 0.35 : 0.14),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Kilau kaca statis di bagian atas kotak.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 20,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.42),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: anim,
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: ikon,
          ),
          _sapuanCahaya(),
        ],
      ),
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tanganiTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 54,
              height: 42,
              child: Center(
                child: AnimatedBuilder(
                  animation: _pantul,
                  builder: (context, child) => Transform.translate(
                    offset: Offset(0, _lompatPantul.value),
                    child: Transform.scale(
                      scale: _skalaPantul.value,
                      child: child,
                    ),
                  ),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: magnifikasi),
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutBack,
                    builder: (context, skala, child) =>
                        Transform.scale(scale: skala, child: child),
                    // Setiap kotak ikon punya lapisan sendiri sehingga
                    // sapuan cahaya tiap frame hanya menggambar ulang kotak
                    // kecil ini, bukan seluruh dock atau halaman.
                    child: RepaintBoundary(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 240),
                        opacity: aktif ? 1.0 : 0.9,
                        child: kotakIkon,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOut,
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: aktif ? warna : Colors.transparent,
                boxShadow: aktif
                    ? [
                        BoxShadow(
                          color: warna.withValues(alpha: 0.7),
                          blurRadius: 6,
                        ),
                      ]
                    : const [],
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: TextStyle(
                color: warnaLabel,
                fontSize: 9,
                fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: -0.1,
              ),
              child: Text(
                widget.tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
