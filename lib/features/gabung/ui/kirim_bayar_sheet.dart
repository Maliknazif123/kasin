// "Aku sudah bayar": pilih periode, nominal, foto bukti, lalu kirim ke bendahara.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/rupiah.dart';
import '../../../core/providers.dart';
import '../data/gabung_repository.dart';
import '../data/grup_saya.dart';

/// Batas ukuran foto bukti (byte) supaya muat di satu dokumen Firestore.
const batasBukti = 330 * 1024;

Future<void> bukaKirimBayar(BuildContext context, DataGrupSaya data) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => KirimBayarSheet(data: data),
);

class KirimBayarSheet extends ConsumerStatefulWidget {
  const KirimBayarSheet({super.key, required this.data});
  final DataGrupSaya data;

  @override
  ConsumerState<KirimBayarSheet> createState() => _KirimBayarSheetState();
}

class _KirimBayarSheetState extends ConsumerState<KirimBayarSheet> {
  late final _pilihan = widget.data.periodeBisaDiajukan;
  late int? _periode = _pilihan.isEmpty ? null : _pilihan.last;
  late final _nominal = TextEditingController(
    text: angka(widget.data.ringkasan.iuran * (widget.data.saya?.bagian ?? 2) ~/ 2),
  );
  final _catatan = TextEditingController();
  List<int>? _foto;
  bool _sibuk = false;
  String? _galat;

  @override
  void dispose() {
    _nominal.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _ambilFoto(ImageSource sumber) async {
    try {
      final f = await ImagePicker().pickImage(source: sumber, maxWidth: 900, maxHeight: 1400, imageQuality: 60);
      if (f == null) return;
      final isi = await f.readAsBytes();
      setState(() {
        _foto = isi.length > batasBukti ? null : isi;
        _galat = isi.length > batasBukti ? 'Fotonya terlalu besar. Coba screenshot bukti transfernya saja.' : null;
      });
    } catch (e) {
      setState(() => _galat = 'Tidak bisa membuka foto: $e');
    }
  }

  Future<void> _kirim() async {
    final r = widget.data.ringkasan;
    final nominal = bacaNominal(_nominal.text);
    if (_periode == null || nominal == null || nominal <= 0) {
      setState(() => _galat = 'Pilih periode dan isi nominalnya.');
      return;
    }
    setState(() {
      _sibuk = true;
      _galat = null;
    });
    try {
      await ref
          .read(gabungRepositoryProvider)
          .kirimBayar(
            widget.data.kode,
            anggotaId: widget.data.akun!.anggotaId!,
            periode: r.kunciPeriode[_periode!],
            nominal: nominal,
            catatan: _catatan.text,
            bukti: _foto == null ? '' : base64Encode(_foto!),
            sekarang: ref.read(jamProvider)(),
          );
      await ref.read(grupSayaProvider.notifier).segarkan();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Terkirim! Tinggal tunggu bendahara konfirmasi.')),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _galat = '$e');
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.data.ringkasan;
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom + MediaQuery.viewPaddingOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Aku sudah bayar', style: teks.headlineSmall),
            const SizedBox(height: 4),
            const Text('Bendahara akan cek lalu konfirmasi. Status kamu berubah jadi lunas setelah diterima.'),
            const SizedBox(height: 16),
            if (_pilihan.isEmpty)
              const Text('Semua iuran kamu sudah lunas atau sedang menunggu konfirmasi. Mantap!')
            else ...[
              Text('Iuran ${r.satuan}', style: teks.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final i in _pilihan)
                    ChoiceChip(
                      label: Text(r.labelPeriode[i]),
                      selected: _periode == i,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _periode = i),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nominal,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Nominal', prefixText: 'Rp'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _catatan,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Catatan (opsional)', hintText: 'misal: transfer BCA / titip ke Raka'),
              ),
              Text('Foto bukti (opsional)', style: teks.titleSmall),
              const SizedBox(height: 8),
              if (_foto != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(_fotoBytes, height: 160, fit: BoxFit.cover),
                ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _ambilFoto(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Kamera'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _ambilFoto(ImageSource.gallery),
                      icon: const Icon(Icons.image_outlined),
                      label: const Text('Galeri'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _sibuk ? null : _kirim, child: Text(_sibuk ? 'Mengirim...' : 'Kirim ke bendahara')),
            ],
            if (_galat != null) ...[
              const SizedBox(height: 10),
              Text(_galat!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ],
        ),
      ),
    );
  }

  Uint8List get _fotoBytes => Uint8List.fromList(_foto!);
}
