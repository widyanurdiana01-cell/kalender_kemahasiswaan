import 'package:flutter_test/flutter_test.dart';
import 'package:kalender_kemahasiswaan/model_agenda.dart';

void main() {
  test('waktu mulai dan selesai tersimpan lewat penanda deskripsi', () {
    final agenda = AgendaAcara(
      id: 'uji',
      judul: 'Rapat',
      deskripsi: 'Koordinasi program kerja',
      waktu: DateTime(2026, 11, 2, 8, 0),
      waktuSelesai: DateTime(2026, 11, 2, 10, 30),
      lokasi: 'Ruang BEM',
      ormawaId: 'bem',
    );

    final peta = agenda.kePeta();
    expect(peta['tanggal'], '2026-11-02');
    expect(peta['deskripsi'], contains('[[waktu:08:00-10:30]]'));

    final hasil = AgendaAcara.dariPeta(peta)!;
    expect(hasil.deskripsi, 'Koordinasi program kerja');
    expect(hasil.waktu, DateTime(2026, 11, 2, 8, 0));
    expect(hasil.waktuSelesai, DateTime(2026, 11, 2, 10, 30));
    expect(hasil.rentangWaktuTeks, '08.00–10.30');
    expect(hasil.sepanjangHari, isFalse);
  });

  test('agenda sepanjang hari tidak memakai penanda waktu', () {
    final agenda = AgendaAcara(
      id: 'uji-2',
      judul: 'Lomba',
      deskripsi: '',
      waktu: DateTime(2026, 11, 3),
      lokasi: 'Lapangan',
      ormawaId: 'ukm1',
    );

    final peta = agenda.kePeta();
    expect(peta['deskripsi'], '');

    final hasil = AgendaAcara.dariPeta(peta)!;
    expect(hasil.sepanjangHari, isTrue);
    expect(hasil.rentangWaktuTeks, 'Seharian');
  });

  test('kegiatan beberapa hari tersimpan lewat penanda tanggal selesai', () {
    final agenda = AgendaAcara(
      id: 'uji-3',
      judul: 'Kemahasiswaan Expo',
      deskripsi: 'Pameran program kerja',
      waktu: DateTime(2026, 11, 2, 8, 0),
      waktuSelesai: DateTime(2026, 11, 5, 12, 0),
      tanggalSelesai: DateTime(2026, 11, 5),
      lokasi: 'Lapangan',
      ormawaId: 'bem',
    );

    expect(agenda.beberapaHari, isTrue);
    expect(agenda.jumlahHari, 4);
    expect(agenda.labelWaktuRingkas, '4 hari');
    expect(agenda.mencakupHari(DateTime(2026, 11, 4)), isTrue);
    expect(agenda.mencakupHari(DateTime(2026, 11, 6)), isFalse);
    expect(agenda.hariDilalui, hasLength(4));
    expect(agenda.nomorHari(DateTime(2026, 11, 4)), 3);

    final peta = agenda.kePeta();
    expect(peta['tanggal'], '2026-11-02');
    expect(peta['deskripsi'], contains('[[selesai:2026-11-05]]'));
    expect(peta['deskripsi'], contains('[[waktu:08:00-12:00]]'));

    final hasil = AgendaAcara.dariPeta(peta)!;
    expect(hasil.deskripsi, 'Pameran program kerja');
    expect(hasil.waktu, DateTime(2026, 11, 2, 8, 0));
    expect(hasil.waktuSelesai, DateTime(2026, 11, 5, 12, 0));
    expect(hasil.tanggalSelesai, DateTime(2026, 11, 5));
    expect(hasil.jumlahHari, 4);
    expect(hasil.rentangWaktuTeks, '08.00–12.00');
  });

  test('kegiatan beberapa hari sepanjang hari tetap tanpa penanda waktu', () {
    final agenda = AgendaAcara(
      id: 'uji-4',
      judul: 'Pekan Olahraga',
      deskripsi: '',
      waktu: DateTime(2026, 11, 9),
      tanggalSelesai: DateTime(2026, 11, 11),
      lokasi: 'GOR',
      ormawaId: 'ukm1',
    );

    final peta = agenda.kePeta();
    expect(peta['deskripsi'], '[[selesai:2026-11-11]]');

    final hasil = AgendaAcara.dariPeta(peta)!;
    expect(hasil.sepanjangHari, isTrue);
    expect(hasil.jumlahHari, 3);
    expect(hasil.deskripsi, '');
  });

  test('agenda lama tanpa penanda tanggal selesai tetap terbaca satu hari', () {
    final hasil = AgendaAcara.dariPeta({
      'id': 'lama',
      'judul': 'Rapat Lama',
      'deskripsi': 'Catatan\n[[waktu:09:00-11:00]]',
      'tanggal': '2026-11-02',
      'lokasi': 'Aula',
      'ormawa': 'senat',
    })!;

    expect(hasil.deskripsi, 'Catatan');
    expect(hasil.waktuSelesai, DateTime(2026, 11, 2, 11, 0));
    expect(hasil.beberapaHari, isFalse);
    expect(hasil.jumlahHari, 1);
  });

  test('tanggal selesai sebelum tanggal mulai diabaikan', () {
    final hasil = AgendaAcara.dariPeta({
      'id': 'salah',
      'judul': 'Salah Tanggal',
      'deskripsi': '[[selesai:2026-10-30]]',
      'tanggal': '2026-11-02',
      'lokasi': 'Aula',
      'ormawa': 'senat',
    })!;

    expect(hasil.beberapaHari, isFalse);
    expect(hasil.deskripsi, '');
  });
}
