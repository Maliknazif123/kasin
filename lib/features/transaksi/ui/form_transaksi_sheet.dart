// Lembar untuk mencatat pengeluaran atau pemasukan lain.
// Iuran anggota tidak dicatat di sini, tapi lewat menu Anggota.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../data/transaksi_repository.dart';

Future<void> bukaFormTransaksi(BuildContext context) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const FormTransaksiSheet(),
);

class FormTransaksiSheet extends ConsumerStatefulWidget {
  const FormTransaksiSheet({super.key});

  @override
  ConsumerState<FormTransaksiSheet> createState() => _FormTransaksiSheetState();
}

class _FormTransaksiSheetState extends ConsumerState<FormTransaksiSheet> {
  final _form = GlobalKey<FormState>();
  final _nominal = TextEditingController();
  final _catatan = TextEditingController();
  var _jenis = JenisTransaksi.pengeluaran;
  late DateTime _tanggal = hariSaja(ref.read(jamProvider)());

  @override
  void dispose() {
    _nominal.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final sekarang = ref.read(jamProvider)();
    final t = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(sekarang.year - 5),
      lastDate: DateTime(sekarang.year + 1, 12, 31),
    );
    if (t != null) setState(() => _tanggal = t);
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    final pesan = ScaffoldMessenger.of(context);
    await ref
        .read(transaksiRepositoryProvider)
        .tambah(jenis: _jenis, nominal: bacaNominal(_nominal.text)!, catatan: _catatan.text, tanggal: _tanggal);
    if (!mounted) return;
    Navigator.pop(context);
    pesan.showSnackBar(
      SnackBar(content: Text(_jenis == JenisTransaksi.pemasukan ? 'Pemasukan dicatat' : 'Pengeluaran dicatat')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom + MediaQuery.viewPaddingOf(context).bottom),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Catat transaksi', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            SegmentedButton<JenisTransaksi>(
              segments: const [
                ButtonSegment(value: JenisTransaksi.pengeluaran, label: Text('Pengeluaran')),
                ButtonSegment(value: JenisTransaksi.pemasukan, label: Text('Pemasukan lain')),
              ],
              selected: {_jenis},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _jenis = s.first),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _nominal,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [PemisahRibuanFormatter()],
              decoration: const InputDecoration(labelText: 'Nominal', prefixText: 'Rp '),
              validator: (v) => (bacaNominal(v ?? '') ?? 0) <= 0 ? 'Isi nominalnya dulu' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _catatan,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Buat apa',
                hintText: _jenis == JenisTransaksi.pengeluaran ? 'Beli spidol' : 'Sumbangan wali kelas',
              ),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Tulis keterangannya ya' : null,
            ),
            OutlinedButton.icon(
              onPressed: _pilihTanggal,
              icon: const Icon(Icons.event_outlined),
              label: Text(tanggalPanjang(_tanggal)),
            ),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: warnaLime, foregroundColor: warnaHitam),
              onPressed: _simpan,
              child: const Text('Simpan'),
            ),
            const SizedBox(height: 8),
            Text(
              'Iuran anggota dicatat dari menu Anggota, cukup ketuk namanya.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: context.gaya.redup),
            ),
          ],
        ),
      ),
    );
  }
}
