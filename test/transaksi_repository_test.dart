import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasin/core/database/app_database.dart';
import 'package:kasin/features/anggota/data/anggota_repository.dart';
import 'package:kasin/features/iuran/domain/periode.dart';
import 'package:kasin/features/transaksi/data/transaksi_repository.dart';

void main() {
  late AppDatabase db;
  late TransaksiRepository repo;
  late AnggotaData nadia;
  const minggu = JenisPeriode.mingguan;
  final kini = DateTime(2026, 12, 12, 13, 30);

  setUp(() async {
    db = AppDatabase.untukTes(NativeDatabase.memory());
    repo = TransaksiRepository(db);
    final id = await AnggotaRepository(db).tambah('Nadia', sejak: '2026-11-30');
    nadia = await (db.select(db.anggota)..where((a) => a.id.equals(id))).getSingle();
  });
  tearDown(() => db.close());

  test('bayar iuran minggu ini tercatat hari ini', () async {
    await repo.bayarIuran(anggota: nadia, kunci: '2026-12-07', jenis: minggu, nominal: 20000, sekarang: kini);
    final t = await db.select(db.transaksi).getSingle();
    expect(t.nominal, 20000);
    expect(t.jenis, JenisTransaksi.pemasukan);
    expect(t.tanggal, DateTime(2026, 12, 12));
    expect(t.periode, '2026-12-07');
    expect(t.catatan, 'Iuran Nadia');
  });

  test('bayar iuran minggu lalu memakai tanggal awal periode', () async {
    await repo.bayarIuran(anggota: nadia, kunci: '2026-11-30', jenis: minggu, nominal: 20000, sekarang: kini);
    expect((await db.select(db.transaksi).getSingle()).tanggal, DateTime(2026, 11, 30));
  });

  test('tidak tercatat dua kali, dan bisa dibatalkan', () async {
    await repo.bayarIuran(anggota: nadia, kunci: '2026-12-07', jenis: minggu, nominal: 20000, sekarang: kini);
    await repo.bayarIuran(anggota: nadia, kunci: '2026-12-07', jenis: minggu, nominal: 20000, sekarang: kini);
    expect(await db.select(db.transaksi).get(), hasLength(1));
    await repo.batalIuran(anggotaId: nadia.id, kunci: '2026-12-07');
    expect(await db.select(db.transaksi).get(), isEmpty);
  });

  test('menghapus anggota tetap menyimpan iurannya sebagai pemasukan', () async {
    await repo.bayarIuran(anggota: nadia, kunci: '2026-12-07', jenis: minggu, nominal: 20000, sekarang: kini);
    await AnggotaRepository(db).hapus(nadia.id);
    final t = await db.select(db.transaksi).getSingle();
    expect(t.anggotaId, isNull);
    expect(t.nominal, 20000);
  });

  test('hapus lalu pulihkan transaksi', () async {
    final id = await repo.tambah(jenis: JenisTransaksi.pengeluaran, nominal: 35000, catatan: ' Spidol ', tanggal: kini);
    final t = await (db.select(db.transaksi)..where((x) => x.id.equals(id))).getSingle();
    expect(t.catatan, 'Spidol');
    await repo.hapus(id);
    await repo.pulihkan(t);
    expect(await db.select(db.transaksi).getSingle(), t);
  });
}
