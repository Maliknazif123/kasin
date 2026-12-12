// Layar rakit avatar: pratinjau besar, pilih bagian, lalu pilih gaya.

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/avatar.dart';

/// Buka editor. Mengembalikan kode avatar baru, atau null kalau batal.
Future<String?> bukaEditorAvatar(BuildContext context, {String? awal, String judul = 'Rakit avatar'}) =>
    Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => EditorAvatarPage(awal: Avatar.dariKode(awal) ?? Avatar.acak(), judul: judul)),
    );

class EditorAvatarPage extends StatefulWidget {
  const EditorAvatarPage({super.key, required this.awal, this.judul = 'Rakit avatar'});
  final Avatar awal;
  final String judul;

  @override
  State<EditorAvatarPage> createState() => _EditorAvatarPageState();
}

class _EditorAvatarPageState extends State<EditorAvatarPage> {
  late Avatar _avatar = widget.awal;
  int _bagian = 1;

  @override
  Widget build(BuildContext context) {
    final bagian = bagianAvatar[_bagian];
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.judul),
        actions: [
          IconButton(
            tooltip: 'Acak',
            icon: const Icon(Icons.casino_outlined),
            onPressed: () => setState(() => _avatar = Avatar.acak()),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          SvgPicture.string(avatarSvg(_avatar), width: 168, height: 168),
          const SizedBox(height: 14),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: bagianAvatar.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(bagianAvatar[i].judul),
                selected: i == _bagian,
                showCheckmark: false,
                onSelected: (_) => setState(() => _bagian = i),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 110,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.82,
              ),
              itemCount: bagian.jumlah,
              itemBuilder: (_, i) {
                final contoh = _avatar.ganti(_bagian, i);
                final dipilih = _avatar.nilai[_bagian] == i;
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => setState(() => _avatar = contoh),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: dipilih ? context.gaya.garis : Colors.transparent, width: 3),
                      color: dipilih ? warnaLime.withValues(alpha: 0.25) : null,
                    ),
                    child: Column(
                      children: [
                        Expanded(child: SvgPicture.string(avatarSvg(contoh))),
                        const SizedBox(height: 4),
                        Text(
                          bagian.label[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, fontWeight: dipilih ? FontWeight.w700 : FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  textStyle: const TextStyle(fontFamily: fontTeks, fontWeight: FontWeight.w700, fontSize: 16),
                ),
                onPressed: () => Navigator.pop(context, _avatar.kode),
                child: const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Text('Simpan avatar')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
