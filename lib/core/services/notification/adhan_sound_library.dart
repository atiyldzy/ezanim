/// Ezan ses dosyaları kataloğu.
/// Üretim ortamında dosyaları `assets/audio/` klasörüne yerleştirin.
class AdhanSoundLibrary {
  // ────────────────────────────────────────────────────
  // Asset yolları  (pubspec.yaml'daki assets/ bölümüyle eşleşmeli)
  // ────────────────────────────────────────────────────
  static const String arabicAdhanMakkah  = 'assets/audio/adhan_arabic_makkah.mp3';
  static const String arabicAdhanMadinah = 'assets/audio/adhan_arabic_madinah.mp3';
  static const String turkishAdhan       = 'assets/audio/adhan_turkish.mp3';
  static const String shortChime        = 'assets/audio/chime_short.mp3';
  static const String silentMode        = '';            // Bildirim sesi yok

  // ────────────────────────────────────────────────────
  // Kullanıcıya sunulan seçenekler listesi
  // ────────────────────────────────────────────────────
  static const List<Map<String, String>> options = [
    {
      'id': 'arabic_makkah',
      'label': 'Arapça Ezan (Mekke)',
      'asset': arabicAdhanMakkah,
    },
    {
      'id': 'arabic_madinah',
      'label': 'Arapça Ezan (Medine)',
      'asset': arabicAdhanMadinah,
    },
    {
      'id': 'turkish',
      'label': 'Türkçe Ezan',
      'asset': turkishAdhan,
    },
    {
      'id': 'chime',
      'label': 'Kısa Ses Tonu',
      'asset': shortChime,
    },
    {
      'id': 'silent',
      'label': 'Sessiz',
      'asset': silentMode,
    },
  ];

  static String assetById(String id) {
    return options.firstWhere(
      (o) => o['id'] == id,
      orElse: () => options.first,
    )['asset']!;
  }

  static String labelById(String id) {
    return options.firstWhere(
      (o) => o['id'] == id,
      orElse: () => options.first,
    )['label']!;
  }
}
