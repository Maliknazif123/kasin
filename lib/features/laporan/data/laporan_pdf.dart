// Membuat laporan kas bulanan dalam bentuk PDF untuk dibagikan ke anggota.

import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../iuran/domain/periode.dart';
import '../domain/laporan.dart';

/// Font dikirim dari luar supaya bisa dibaca dari aset (aplikasi) atau file (tes).
class FontLaporan {
  const FontLaporan({required this.biasa, required this.tebal, required this.judul});
  final ByteData biasa;
  final ByteData tebal;
  final ByteData judul;
}

const _lime = PdfColor.fromInt(0xFFC6F432);
const _ungu = PdfColor.fromInt(0xFFC9B8FF);
const _oranye = PdfColor.fromInt(0xFFFF8A3D);
const _hitam = PdfColor.fromInt(0xFF111111);
const _abu = PdfColor.fromInt(0xFF666666);

Future<Uint8List> buatPdfLaporan({
  required Laporan laporan,
  required String namaGrup,
  required JenisPeriode jenis,
  required FontLaporan font,
  required DateTime dibuat,
}) {
  final biasa = pw.Font.ttf(font.biasa);
  final tebal = pw.Font.ttf(font.tebal);
  final judul = pw.Font.ttf(font.judul);
  final l = laporan;
  final doc = pw.Document(title: 'Laporan kas $namaGrup ${namaBulan(l.bulan)}', author: 'Kaskuy');
  pw.BoxDecoration kotak(PdfColor warna) => pw.BoxDecoration(
    color: warna,
    border: pw.Border.all(color: _hitam, width: 1.5),
    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
  );

  pw.Widget angkaKartu(String label, int nilai, PdfColor warna) => pw.Expanded(
    child: pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: kotak(warna),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 9)),
          pw.SizedBox(height: 2),
          pw.Text(rupiah(nilai), style: pw.TextStyle(font: judul, fontSize: 14)),
        ],
      ),
    ),
  );

  doc.addPage(
    pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData.withFont(base: biasa, bold: tebal),
      ),
      footer: (c) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Dibuat pakai Kaskuy, ${tanggalPanjang(dibuat)}', style: const pw.TextStyle(fontSize: 8, color: _abu)),
          pw.Text('Hal. ${c.pageNumber}/${c.pagesCount}', style: const pw.TextStyle(fontSize: 8, color: _abu)),
        ],
      ),
      build: (c) => [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: const pw.BoxDecoration(color: _lime, borderRadius: pw.BorderRadius.all(pw.Radius.circular(20))),
          child: pw.Text('LAPORAN KAS · ${namaBulan(l.bulan).toUpperCase()}', style: pw.TextStyle(font: tebal, fontSize: 9)),
        ),
        pw.SizedBox(height: 8),
        pw.Text(namaGrup, style: pw.TextStyle(font: judul, fontSize: 26)),
        pw.SizedBox(height: 14),
        pw.Row(
          children: [
            angkaKartu('Saldo awal bulan', l.saldoAwalBulan, PdfColors.white),
            pw.SizedBox(width: 8),
            angkaKartu('Masuk', l.masuk, _lime),
            pw.SizedBox(width: 8),
            angkaKartu('Keluar', l.keluar, _ungu),
            pw.SizedBox(width: 8),
            angkaKartu('Saldo akhir', l.saldoAkhir, PdfColors.white),
          ],
        ),
        pw.SizedBox(height: 18),
        pw.Text('Status iuran', style: pw.TextStyle(font: judul, fontSize: 15)),
        pw.SizedBox(height: 6),
        if (l.iuran.isEmpty)
          pw.Text('Belum ada anggota.', style: const pw.TextStyle(color: _abu))
        else
          pw.TableHelper.fromTextArray(
            headers: ['Anggota', for (final k in l.periode) labelPeriode(k, jenis), 'Lunas'],
            data: [
              for (final b in l.iuran)
                [
                  b.anggota.nama,
                  for (final s in b.lunas) s == null ? '·' : (s ? 'Lunas' : 'Belum'),
                  '${b.jumlahLunas}/${b.lunas.where((s) => s != null).length}',
                ],
            ],
            headerStyle: pw.TextStyle(font: tebal, fontSize: 9),
            headerDecoration: const pw.BoxDecoration(color: _lime),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellAlignments: {for (var i = 1; i <= l.periode.length + 1; i++) i: pw.Alignment.center},
            border: pw.TableBorder.all(color: _hitam, width: 0.8),
            textStyleBuilder: (kolom, isi, baris) =>
                isi == 'Belum' ? pw.TextStyle(font: tebal, fontSize: 9, color: _oranye) : null,
          ),
        pw.SizedBox(height: 18),
        pw.Text('Rincian transaksi', style: pw.TextStyle(font: judul, fontSize: 15)),
        pw.SizedBox(height: 6),
        if (l.transaksi.isEmpty)
          pw.Text('Tidak ada transaksi bulan ini.', style: const pw.TextStyle(color: _abu))
        else
          pw.TableHelper.fromTextArray(
            headers: ['Tanggal', 'Keterangan', 'Masuk', 'Keluar'],
            data: [
              for (final t in l.transaksi)
                [
                  tanggalPendek(t.tanggal),
                  t.catatan.isEmpty ? '-' : t.catatan,
                  t.jenis.name == 'pemasukan' ? angka(t.nominal) : '',
                  t.jenis.name == 'pengeluaran' ? angka(t.nominal) : '',
                ],
              ['', 'Total', angka(l.masuk), angka(l.keluar)],
            ],
            headerStyle: pw.TextStyle(font: tebal, fontSize: 9),
            headerDecoration: const pw.BoxDecoration(color: _lime),
            cellStyle: const pw.TextStyle(fontSize: 9),
            columnWidths: {
              0: const pw.FixedColumnWidth(60),
              1: const pw.FlexColumnWidth(),
              2: const pw.FixedColumnWidth(70),
              3: const pw.FixedColumnWidth(70),
            },
            cellAlignments: {2: pw.Alignment.centerRight, 3: pw.Alignment.centerRight},
            border: pw.TableBorder.all(color: _hitam, width: 0.8),
          ),
      ],
    ),
  );
  return doc.save();
}
