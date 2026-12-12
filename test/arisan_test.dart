import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasin/core/database/app_database.dart';
import 'package:kasin/features/anggota/data/anggota_repository.dart';
import 'package:kasin/features/arisan/data/arisan_repository.dart';
import 'package:kasin/features/arisan/domain/arisan.dart';
import 'package:kasin/features/arisan/domain/kocok_live.dart';

AnggotaData orang(int id) => AnggotaData(id: id, nama: 'A$id', warna: 0, urutan: id, sejak: '2026-01', dibuatPada: DateTime(2026));
UndianData menang(int id, int anggota, int putaran) =>
    UndianData(id: id, anggotaId: anggota, putaran: putaran, nominal: 100000, tanggal: DateTime(2026, 1, id));

void main() {
  final anggota = [orang(1), orang(2), orang(3)];

  test('putaran pertama kalau belum ada kocokan', () {
    expect(putaranAktif(const [], anggota), 1);
    expect(belumMenang(anggota, const [], 1), hasLength(3));
  });

  test('pemenang tidak ikut kocokan lagi di putaran yang sama', () {
    final u = [menang(1, 2, 1)];
    expect(putaranAktif(u, anggota), 1);
    expect(belumMenang(anggota, u, 1).map((a) => a.id), [1, 3]);
    expect(pemenangPutaran(u, 1).single.anggotaId, 2);
  });

  test('putaran baru dimulai setelah semua dapat', () {
    final u = [menang(1, 2, 1), menang(2, 1, 1), menang(3, 3, 1)];
    expect(putaranAktif(u, anggota), 2);
    expect(belumMenang(anggota, u, 2), hasLength(3));
  });

  test('kocok memilih salah satu peserta', () {
    final hasil = {for (var i = 0; i < 50; i++) kocok(anggota, Random(i)).id};
    expect(hasil, containsAll([1, 2, 3]));
    expect(() => kocok(const []), throwsStateError);
  });

  test('nominal dan pesan pemenang', () {
    expect(nominalArisan(20000, 6), 120000);
    final p = pesanPemenang(grup: 'Arisan RT', pemenang: 'Raka', putaran: 1, nominal: 120000, sisa: ['Nadia', 'Bima']);
    expect(p, contains('Selamat Raka! Kamu dapat Rp120.000.'));
    expect(p, contains('Yang belum dapat: Nadia, Bima'));
  });

  test('menghapus anggota ikut menghapus riwayat undiannya', () async {
    final db = AppDatabase.untukTes(NativeDatabase.memory());
    addTearDown(db.close);
    final id = await AnggotaRepository(db).tambah('Raka', sejak: '2026-01');
    await ArisanRepository(db).simpanPemenang(anggotaId: id, putaran: 1, nominal: 1, tanggal: DateTime(2026));
    await AnggotaRepository(db).hapus(id);
    expect(await db.select(db.undian).get(), isEmpty);
  });

  test('kocok live: JSON bolak-balik dan sudut akhir tepat di irisan pemenang', () {
    final live = KocokLive(
      sesi: 3,
      ronde: 2,
      status: StatusLive.putar,
      putaran: 1,
      nominal: 120000,
      peserta: const [PesertaRoda(id: 5, nama: 'Nadia', warna: 1, avatar: 'v1:1'), PesertaRoda(id: 9, nama: 'Bima', warna: 2)],
      dibuat: DateTime.utc(2026, 12, 12, 10),
      mulai: DateTime.utc(2026, 12, 12, 10, 0, 4),
      pemenangId: 9,
      geser: -0.3,
    );
    final balik = KocokLive.dariJson(live.keJson())!;
    expect(balik.pemenang!.nama, 'Bima');
    expect(balik.peserta.first.avatar, 'v1:1');
    expect(balik.mulai, live.mulai);
    expect(balik.aktifPada(DateTime.utc(2026, 12, 12, 10, 5)), isTrue);
    expect(balik.aktifPada(DateTime.utc(2026, 12, 12, 11)), isFalse);
    expect(KocokLive.dariJson('rusak'), isNull);

    // Irisan di bawah jarum (atas) setelah roda berhenti harus irisan pemenang.
    for (final n in [1, 2, 4, 7, 12]) {
      for (var i = 0; i < n; i++) {
        for (final geser in [-0.5, 0.0, 0.49]) {
          final s = sudutAkhir(i, n, geser);
          final relatif = ((-s) % (2 * pi) + 2 * pi) % (2 * pi);
          expect((relatif / (2 * pi / n)).floor() % n, i);
        }
      }
    }
  });
}
