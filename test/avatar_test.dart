import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasin/features/avatar/domain/avatar.dart';

void main() {
  test('kode avatar bolak-balik dan nilai dibatasi', () {
    final a = Avatar([1, 2, 3, 4, 5, 1, 2, 3, 4, 2]);
    expect(Avatar.dariKode(a.kode), a);
    expect(Avatar([99, -5]).nilai.take(2), [bagianAvatar[0].jumlah - 1, 0]);
    expect(Avatar.dariKode('v1:1.2'), isNotNull);
    expect(Avatar.dariKode('rusak'), isNull);
    expect(Avatar.dariKode('v1:a.b'), isNull);
    expect(Avatar.dariKode(null), isNull);
    expect(a.ganti(1, 6).rambut, 6);
  });

  test('semua kombinasi menghasilkan SVG utuh', () {
    final r = Random(1);
    for (var i = 0; i < 200; i++) {
      final svg = avatarSvg(Avatar.acak(r));
      expect(svg, startsWith('<svg'));
      expect(svg, endsWith('</svg>'));
      expect(svg.contains('null'), isFalse);
    }
    for (var b = 0; b < bagianAvatar.length; b++) {
      for (var p = 0; p < bagianAvatar[b].jumlah; p++) {
        expect(avatarSvg(Avatar(List.filled(10, 0)).ganti(b, p)), endsWith('</svg>'));
      }
    }
  });
}
