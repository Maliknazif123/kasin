import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:http/testing.dart';
import 'package:kasin/core/database/app_database.dart';
import 'package:kasin/features/iuran/domain/periode.dart';
import 'package:kasin/features/laporan_online/data/laporan_online_repository.dart';
import 'package:kasin/features/laporan_online/domain/ringkasan_online.dart';
import 'package:kasin/features/pengaturan/data/pengaturan_repository.dart';

AnggotaData orang(int id, String nama, {String sejak = '2026-01'}) =>
    AnggotaData(id: id, nama: nama, warna: 0xFFC6F432, urutan: id, sejak: sejak, dibuatPada: DateTime(2026));

TransaksiData iuran(int id, int anggotaId, String periode, DateTime t) => TransaksiData(
  id: id,
  jenis: JenisTransaksi.pemasukan,
  nominal: 20000,
  catatan: '',
  tanggal: t,
  anggotaId: anggotaId,
  periode: periode,
  dibuatPada: t,
);

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  test('kode laporan 12 karakter dan link benar', () {
    final k = buatKodeLaporan();
    expect(k.length, 12);
    expect(linkLaporan('abc'), 'https://maliknazif123.github.io/kasin/laporan/?k=abc');
  });

  test('ringkasan berisi status iuran 4 periode dan saldo', () {
    const grup = InfoGrup(nama: 'Kas A', iuran: 20000, periode: JenisPeriode.bulanan, target: 100000, saldoAwal: 10000);
    final r = buatRingkasanOnline(
      grup: grup,
      anggota: [orang(1, 'Raka'), orang(2, 'Nadia', sejak: '2026-12')],
      semua: [
        iuran(1, 1, '2026-12', DateTime(2026, 12, 2)),
        iuran(2, 1, '2026-11', DateTime(2026, 11, 2)),
        TransaksiData(
          id: 3,
          jenis: JenisTransaksi.pengeluaran,
          nominal: 5000,
          catatan: 'Spidol',
          tanggal: DateTime(2026, 12, 5),
          dibuatPada: DateTime(2026, 12, 5),
        ),
      ],
      sekarang: DateTime(2026, 12, 12),
    );
    expect(r['saldo'], 45000);
    expect(r['persenTarget'], 45);
    expect(r['belumBayar'], 1);
    expect((r['labelPeriode'] as List).length, 4);
    final a = r['anggota'] as List;
    expect((a[0] as Map)['iuran'], [0, 0, 1, 1]);
    expect((a[1] as Map)['iuran'], [null, null, null, 0]);
    final t = r['transaksi'] as List;
    expect((t.first as Map)['catatan'], 'Spidol');
    expect((t[1] as Map)['catatan'], 'Iuran Raka');
    expect(jsonEncode(r), isNotEmpty);
  });

  test('unggah masuk anonim, menulis dokumen, lalu memakai ulang akun', () async {
    final db = AppDatabase.untukTes(NativeDatabase.memory());
    addTearDown(db.close);
    final permintaan = <http.Request>[];
    final klien = MockClient((req) async {
      permintaan.add(req);
      if (req.url.path.contains('accounts:signUp')) {
        return http.Response(jsonEncode({'idToken': 't1', 'refreshToken': 'r1', 'localId': 'u1'}), 200);
      }
      if (req.url.host == 'securetoken.googleapis.com') {
        return http.Response(jsonEncode({'id_token': 't2', 'refresh_token': 'r2', 'user_id': 'u1'}), 200);
      }
      return http.Response('{}', 200);
    });
    final repo = LaporanOnlineRepository(PengaturanRepository(db), klien);
    final kode = await repo.unggah({'grup': 'Kas A'}, DateTime(2026, 12, 12));
    expect(kode.length, 12);
    final tulis = permintaan.last;
    expect(tulis.method, 'PATCH');
    expect(tulis.url.path, endsWith('/laporan/$kode'));
    expect(tulis.headers['Authorization'], 'Bearer t1');
    final fields = (jsonDecode(tulis.body) as Map)['fields'] as Map;
    expect(fields['pemilik'], {'stringValue': 'u1'});

    final kode2 = await repo.unggah({'grup': 'Kas A'}, DateTime(2026, 12, 13));
    expect(kode2, kode);
    expect(permintaan.where((r) => r.url.path.contains('signUp')).length, 1);
    expect(permintaan.last.headers['Authorization'], 'Bearer t2');

    await repo.matikan();
    expect(permintaan.last.method, 'DELETE');
    expect(await repo.pantauKode().first, isNull);
  });

  test('pesan jelas kalau server menolak', () async {
    final db = AppDatabase.untukTes(NativeDatabase.memory());
    addTearDown(db.close);
    final klien = MockClient(
      (req) async => http.Response(jsonEncode({'error': {'message': 'PERMISSION_DENIED'}}), 403),
    );
    final repo = LaporanOnlineRepository(PengaturanRepository(db), klien);
    expect(
      () => repo.unggah({}, DateTime(2026, 12, 12)),
      throwsA(isA<GagalOnline>().having((e) => e.pesan, 'pesan', contains('PERMISSION_DENIED'))),
    );
  });
}
