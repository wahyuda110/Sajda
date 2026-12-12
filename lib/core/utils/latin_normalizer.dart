/// Normalisasi transliterasi Latin ke ejaan standar Kemenag RI / pesantren Indonesia
/// yang akurat secara tajwid sekaligus mudah dibaca tanpa simbol titik bawah akademis.
class LatinNormalizer {
  static String toIndonesianStandard(String input) {
    return input
        .replaceAll('Ṡ', 'Ts')
        .replaceAll('ṡ', 'ts')
        .replaceAll('Ż', 'Dz')
        .replaceAll('ż', 'dz')
        .replaceAll('Ṣ', 'Sh')
        .replaceAll('ṣ', 'sh')
        .replaceAll('Ḍ', 'Dh')
        .replaceAll('ḍ', 'dh')
        .replaceAll('Ṭ', 'Th')
        .replaceAll('ṭ', 'th')
        .replaceAll('Ẓ', 'Zh')
        .replaceAll('ẓ', 'zh')
        .replaceAll('Ḥ', 'H')
        .replaceAll('ḥ', 'h')
        .replaceAll('‘', "'")
        .replaceAll('’', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
