// Isian info grup, dipakai di layar mulai dan di pengaturan.

import 'package:material_ui/material_ui.dart';

import '../../../core/format/rupiah.dart';
import '../../iuran/domain/periode.dart';
import '../data/pengaturan_repository.dart';

class IsianGrup {
  IsianGrup([InfoGrup? awal, bool arisan = false])
    : nama = TextEditingController(text: awal?.nama ?? ''),
      iuran = TextEditingController(text: _nominal(awal?.iuran)),
      namaTarget = TextEditingController(text: awal?.namaTarget ?? ''),
      target = TextEditingController(text: _nominal(awal?.target)),
      saldoAwal = TextEditingController(text: _nominal(awal?.saldoAwal)),
      periode = awal?.periode ?? (arisan ? JenisPeriode.bulanan : JenisPeriode.mingguan);

  final TextEditingController nama;
  final TextEditingController iuran;
  final TextEditingController namaTarget;
  final TextEditingController target;
  final TextEditingController saldoAwal;
  JenisPeriode periode;

  static String _nominal(int? n) => n == null || n == 0 ? '' : angka(n);

  InfoGrup hasil() => InfoGrup(
    nama: nama.text.trim(),
    iuran: bacaNominal(iuran.text) ?? 0,
    periode: periode,
    namaTarget: namaTarget.text.trim(),
    target: bacaNominal(target.text) ?? 0,
    saldoAwal: bacaNominal(saldoAwal.text) ?? 0,
  );

  void dispose() {
    for (final c in [nama, iuran, namaTarget, target, saldoAwal]) {
      c.dispose();
    }
  }
}

class FormGrup extends StatefulWidget {
  const FormGrup({super.key, required this.isian, this.arisan = false});

  final IsianGrup isian;

  /// Grup arisan: iuran = setoran per nomor, tanpa target & saldo awal.
  final bool arisan;

  @override
  State<FormGrup> createState() => _FormGrupState();
}

class _FormGrupState extends State<FormGrup> {
  @override
  Widget build(BuildContext context) {
    final i = widget.isian;
    final nominal = [PemisahRibuanFormatter()];
    const jarak = SizedBox(height: 12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: i.nama,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: 'Nama grup',
            hintText: widget.arisan ? 'Arisan Keluarga Besar' : 'Kas XII IPA 2',
            counterText: '',
          ),
          validator: (v) => (v ?? '').trim().isEmpty ? 'Isi nama grup dulu' : null,
        ),
        jarak,
        TextFormField(
          controller: i.iuran,
          keyboardType: TextInputType.number,
          inputFormatters: nominal,
          decoration: InputDecoration(
            labelText: widget.arisan ? 'Setoran arisan per nomor' : 'Iuran per orang',
            prefixText: 'Rp ',
            hintText: widget.arisan ? '500.000' : '20.000',
          ),
          validator: (v) => (bacaNominal(v ?? '') ?? 0) <= 0 ? 'Isi nominal iuran' : null,
        ),
        jarak,
        SegmentedButton<JenisPeriode>(
          segments: [for (final p in JenisPeriode.values) ButtonSegment(value: p, label: Text(p.label))],
          selected: {i.periode},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => i.periode = s.first),
        ),
        if (!widget.arisan) ...[
        jarak,
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: i.namaTarget,
                maxLength: 30,
                decoration: const InputDecoration(labelText: 'Nama target', hintText: 'Study tour', counterText: ''),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                controller: i.target,
                keyboardType: TextInputType.number,
                inputFormatters: nominal,
                decoration: const InputDecoration(labelText: 'Nominal target', prefixText: 'Rp '),
              ),
            ),
          ],
        ),
        jarak,
        TextFormField(
          controller: i.saldoAwal,
          keyboardType: TextInputType.number,
          inputFormatters: nominal,
          decoration: const InputDecoration(
            labelText: 'Saldo awal (kalau sudah ada kas)',
            prefixText: 'Rp ',
            hintText: '0',
          ),
        ),
        ],
      ],
    );
  }
}
