import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'sedang_tes.dart';

/// Ikon kotak membulat berwarna ala ikon aplikasi macOS yang terasa hidup:
/// ada berkas cahaya yang menyapu dari kiri ke kanan serta ikon yang
/// mengambang dan berdenyut halus. Dipakai di panel Profil & Pengaturan agar
/// serasi dengan ikon dock navigasi.
class IkonHidup extends StatefulWidget {
  const IkonHidup({
    super.key,
    required this.ikon,
    required this.warna,
    this.warnaGelap,
    this.ukuran = 36,
    this.radius,
    this.ukuranIkon,
    this.fase = 0,
  });

  final IconData ikon;

  /// Warna dasar kotak ikon.
  final Color warna;

  /// Warna ujung gradien; bila kosong diturunkan otomatis dari [warna].
  final Color? warnaGelap;

  final double ukuran;
  final double? radius;
  final double? ukuranIkon;

  /// Pergeseran fase (bilangan bulat) agar sapuan cahaya antarikon bergantian.
  final int fase;

  @override
  State<IkonHidup> createState() => _IkonHidupState();
}

class _IkonHidupState extends State<IkonHidup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kilau;

  @override
  void initState() {
    super.initState();
    _kilau = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );
    if (!sedangDites) _kilau.repeat();
  }

  @override
  void dispose() {
    _kilau.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.ukuran;
    final radius = widget.radius ?? u * 0.32;
    final warna = widget.warna;
    final warnaGelap =
        widget.warnaGelap ?? Color.lerp(warna, Colors.black, 0.30)!;
    final warnaTerang = Color.lerp(warna, Colors.white, 0.38)!;
    final ukuranIkon = widget.ukuranIkon ?? u * 0.52;

    Widget ikon = Icon(
      widget.ikon,
      size: ukuranIkon,
      color: Colors.white,
      shadows: [
        Shadow(
          color: Colors.black.withValues(alpha: 0.28),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ],
    );

    if (!sedangDites) {
      ikon = AnimatedBuilder(
        animation: _kilau,
        builder: (context, child) {
          final fase = (_kilau.value + widget.fase * 0.24) * 2 * math.pi;
          final naikTurun = math.sin(fase) * (u * 0.035);
          final denyut = 1 + 0.05 * (0.5 + 0.5 * math.sin(fase * 2));
          return Transform.translate(
            offset: Offset(0, naikTurun),
            child: Transform.scale(scale: denyut, child: child),
          );
        },
        child: ikon,
      );
    }

    return RepaintBoundary(
      child: Container(
        width: u,
        height: u,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [warnaTerang, warna, warnaGelap],
            stops: const [0.0, 0.48, 1.0],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.45),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: warna.withValues(alpha: 0.42),
              blurRadius: u * 0.36,
              offset: Offset(0, u * 0.12),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: u * 0.16,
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
              height: u * 0.5,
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
            ikon,
            if (!sedangDites)
              AnimatedBuilder(
                animation: _kilau,
                builder: (context, _) {
                  final t = (_kilau.value + widget.fase * 0.24) % 1.0;
                  if (t > 0.42) return const SizedBox.shrink();
                  final lebarSapuan = u * 0.36;
                  final posisi = (t / 0.42) * (u + 44) - 30;
                  return Positioned(
                    left: posisi,
                    top: -u * 0.4,
                    bottom: -u * 0.4,
                    width: lebarSapuan,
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
              ),
          ],
        ),
      ),
    );
  }
}
