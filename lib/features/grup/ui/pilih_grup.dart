// Multi-grup: pindah antara grup kas dan grup arisan.
//
// Gratis: 1 grup kas + 1 grup arisan. Grup tambahan nanti untuk premium.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/chip_status.dart';
import '../../gabung/data/gabung_repository.dart';
import '../../pengaturan/data/pengaturan_repository.dart';

/// Grup yang sedang dibuka adalah grup arisan.
final grupArisanProvider = Provider<bool>((ref) => ref.watch(slotAktifProvider).value == slotArisan);

class InfoSlot {
  const InfoSlot({required this.slot, this.nama, this.anggota = false});
  final String slot;

  /// Nama grup, null kalau slot ini belum dipakai.
  final String? nama;

  /// True kalau di grup ini kamu anggota (bukan bendahara).
  final bool anggota;
}

Future<InfoSlot> _bacaSlot(AppDatabase db, String slot) async {
  final p = PengaturanRepository(db);
  final grup = await p.pantauGrup().first;
  final peran = await p.baca(GabungRepository.kunciPeran);
  final namaAnggota = peran == 'anggota' ? await p.baca(GabungRepository.kunciCache) : null;
  String? nama = grup?.nama;
  if (peran == 'anggota') nama = _namaDariCache(namaAnggota) ?? 'Grup (anggota)';
  return InfoSlot(slot: slot, nama: nama, anggota: peran == 'anggota');
}

String? _namaDariCache(String? json) {
  if (json == null) return null;
  final m = RegExp(r'"grup":"((?:[^"\\]|\\.)*)"').firstMatch(json);
  return m?.group(1);
}

/// Info semua slot gratis (kas dan arisan).
Future<List<InfoSlot>> bacaSemuaSlot(WidgetRef ref) async {
  final aktif = ref.read(slotAktifProvider).value ?? slotKas;
  final hasil = <InfoSlot>[];
  for (final slot in [slotKas, slotArisan]) {
    if (slot == slotKas) {
      hasil.add(await _bacaSlot(ref.read(databaseProvider), slot));
    } else if (slot == aktif) {
      hasil.add(await _bacaSlot(ref.read(dbAktifProvider), slot));
    } else {
      final db = ref.read(bukaDatabaseProvider)(slot);
      try {
        hasil.add(await _bacaSlot(db, slot));
      } finally {
        await db.close();
      }
    }
  }
  return hasil;
}

Future<void> pindahGrup(WidgetRef ref, String slot) =>
    ref.read(pengaturanIndukProvider).simpan(kunciSlotAktif, slot);

/// Judul grup di beranda. Ketuk untuk pindah grup.
class JudulGrup extends ConsumerWidget {
  const JudulGrup({super.key, required this.sapaan, required this.nama});
  final String sapaan;
  final String nama;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teks = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => bukaPilihGrup(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(sapaan, style: TextStyle(color: context.gaya.redup, fontSize: 13)),
          Row(
            children: [
              Flexible(child: Text(nama, style: teks.headlineSmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 4),
              Tooltip(message: 'Ganti grup', child: Icon(Icons.unfold_more, color: context.gaya.redup)),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> bukaPilihGrup(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => const _PilihGrup(),
);

class _PilihGrup extends ConsumerStatefulWidget {
  const _PilihGrup();

  @override
  ConsumerState<_PilihGrup> createState() => _PilihGrupState();
}

class _PilihGrupState extends ConsumerState<_PilihGrup> {
  late final Future<List<InfoSlot>> _slot = bacaSemuaSlot(ref);

  @override
  Widget build(BuildContext context) {
    final aktif = ref.watch(slotAktifProvider).value ?? slotKas;
    final teks = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: FutureBuilder(
          future: _slot,
          builder: (context, snap) {
            final daftar = snap.data;
            if (daftar == null) return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Grup kamu', style: teks.titleLarge),
                const SizedBox(height: 12),
                for (final s in daftar) ...[
                  _BarisSlot(
                    info: s,
                    aktif: s.slot == aktif,
                    onTap: () async {
                      Navigator.pop(context);
                      if (s.slot != aktif) await pindahGrup(ref, s.slot);
                    },
                  ),
                  const SizedBox(height: 10),
                ],
                Opacity(
                  opacity: 0.6,
                  child: _Kotak(
                    ikon: Icons.add,
                    warna: context.gaya.kartu,
                    judul: 'Tambah grup lagi',
                    sub: 'Buat kas kantor, kos, komunitas, dan lainnya',
                    ekor: const ChipStatus('PREMIUM · SEGERA', latar: warnaHitam, warnaTeks: warnaLime),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BarisSlot extends StatelessWidget {
  const _BarisSlot({required this.info, required this.aktif, required this.onTap});
  final InfoSlot info;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final arisan = info.slot == slotArisan;
    final kosong = info.nama == null;
    return _Kotak(
      onTap: onTap,
      ikon: arisan ? Icons.casino_outlined : Icons.account_balance_wallet_outlined,
      warna: arisan ? warnaUngu : warnaLime,
      judul: kosong ? (arisan ? 'Bikin grup arisan' : 'Bikin grup kas') : info.nama!,
      sub: kosong
          ? (arisan ? 'Arisan keluarga, saudara, atau teman. Gratis.' : 'Kas kelas, kos, atau komunitas. Gratis.')
          : '${arisan ? 'Grup arisan' : 'Grup kas'} · ${info.anggota ? 'kamu anggota' : 'kamu bendahara'}',
      ekor: aktif
          ? const ChipStatus('DIBUKA', latar: warnaHitam, warnaTeks: warnaLime)
          : const Icon(Icons.chevron_right, color: warnaHitam),
    );
  }
}

class _Kotak extends StatelessWidget {
  const _Kotak({required this.ikon, required this.warna, required this.judul, required this.sub, required this.ekor, this.onTap});
  final IconData ikon;
  final Color warna;
  final String judul;
  final String sub;
  final Widget ekor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final gelapTeks = warna == context.gaya.kartu ? null : warnaHitam;
    return Material(
      color: warna,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: context.gaya.garis, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(ikon, color: gelapTeks, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(judul, style: TextStyle(color: gelapTeks, fontWeight: FontWeight.w700, fontSize: 16)),
                    Text(sub, style: TextStyle(color: gelapTeks, fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ekor,
            ],
          ),
        ),
      ),
    );
  }
}

/// Jalankan [kerja] dengan database semua grup gratis (slot → database).
/// Database grup yang tidak sedang dibuka dibuka sebentar lalu ditutup lagi.
Future<T> denganSemuaGrup<T>(WidgetRef ref, Future<T> Function(Map<String, AppDatabase> grup) kerja) async {
  final aktif = ref.read(slotAktifProvider).value ?? slotKas;
  final dibuka = <AppDatabase>[];
  final grup = <String, AppDatabase>{};
  for (final slot in [slotKas, slotArisan]) {
    if (slot == slotKas) {
      grup[slot] = ref.read(databaseProvider);
    } else if (slot == aktif) {
      grup[slot] = ref.read(dbAktifProvider);
    } else {
      final db = ref.read(bukaDatabaseProvider)(slot);
      dibuka.add(db);
      grup[slot] = db;
    }
  }
  try {
    return await kerja(grup);
  } finally {
    for (final db in dibuka) {
      await db.close();
    }
  }
}

/// Slot yang sudah dipakai (ada grup atau sudah gabung sebagai anggota).
Future<bool> slotTerpakai(AppDatabase db) async {
  final p = PengaturanRepository(db);
  return await p.pantauGrup().first != null || await p.baca(GabungRepository.kunciPeran) != null;
}
