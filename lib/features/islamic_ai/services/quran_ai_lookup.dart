import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Live zero-key Diyanet Kur'an-ı Kerim lookup using api.alquran.cloud.
class QuranAiLookup {
  static const Map<String, int> _surahMap = {
    'fatiha': 1,
    'bakara': 2,
    'ali imran': 3,
    'al i imran': 3,
    'imran': 3,
    'nisa': 4,
    'maide': 5,
    'enam': 6,
    'araf': 7,
    'enfal': 8,
    'tevbe': 9,
    'yunus': 10,
    'hud': 11,
    'yusuf': 12,
    'rad': 13,
    'ibrahim': 14,
    'hicr': 15,
    'nahl': 16,
    'isra': 17,
    'kehf': 18,
    'meryem': 19,
    'taha': 20,
    'enbiya': 21,
    'hac': 22,
    'muminun': 23,
    'nur': 24,
    'furkan': 25,
    'suara': 26,
    'neml': 27,
    'kasas': 28,
    'ankebut': 29,
    'rum': 30,
    'lokman': 31,
    'secde': 32,
    'ahzab': 33,
    'sebe': 34,
    'fatir': 35,
    'yasin': 36,
    'saffat': 37,
    'sad': 38,
    'zumer': 39,
    'mumin': 40,
    'gafir': 40,
    'fussilet': 41,
    'sura': 42,
    'zuhruf': 43,
    'duhan': 44,
    'casiye': 45,
    'ahkaf': 46,
    'muhammed': 47,
    'fetih': 48,
    'hucurat': 49,
    'kaf': 50,
    'zariyat': 51,
    'tur': 52,
    'necm': 53,
    'kamer': 54,
    'rahman': 55,
    'vakia': 56,
    'hadid': 57,
    'mucadele': 58,
    'hasr': 59,
    'mumtehine': 60,
    'saf': 61,
    'cuma': 62,
    'munafikun': 63,
    'tegabun': 64,
    'talak': 65,
    'tahrim': 66,
    'mulk': 67,
    'tebareke': 67,
    'kalem': 68,
    'hakka': 69,
    'mearic': 70,
    'nuh': 71,
    'cin': 72,
    'muzzemmil': 73,
    'muddessir': 74,
    'kiyamet': 75,
    'insan': 76,
    'dehr': 76,
    'murselat': 77,
    'nebe': 78,
    'amme': 78,
    'naziat': 79,
    'abese': 80,
    'tekvir': 81,
    'infitar': 82,
    'mutaffifin': 83,
    'insikak': 84,
    'buruc': 85,
    'tarik': 86,
    'ala': 87,
    'gasiye': 88,
    'fecr': 89,
    'beled': 90,
    'sems': 91,
    'leyl': 92,
    'duha': 93,
    'insirah': 94,
    'elem nesrah': 94,
    'tin': 95,
    'alak': 96,
    'kadir': 97,
    'beyyine': 98,
    'zilzal': 99,
    'adiyat': 100,
    'karia': 101,
    'tekasur': 102,
    'asr': 103,
    'humeze': 104,
    'fil': 105,
    'kureys': 106,
    'maun': 107,
    'kevser': 108,
    'kafirun': 109,
    'nasr': 110,
    'tebbet': 111,
    'mesed': 111,
    'ihlas': 112,
    'felak': 113,
    'nas': 114,
  };

  static const Map<int, String> _turkishSurahNames = {
    1: 'Fâtiha',
    2: 'Bakara',
    3: 'Âl-i İmrân',
    4: 'Nisâ',
    5: 'Mâide',
    6: 'En\'âm',
    7: 'A\'râf',
    8: 'Enfâl',
    9: 'Tevbe',
    10: 'Yûnus',
    11: 'Hûd',
    12: 'Yûsuf',
    13: 'Ra\'d',
    14: 'İbrâhîm',
    15: 'Hicr',
    16: 'Nahl',
    17: 'İsrâ',
    18: 'Kehf',
    19: 'Meryem',
    20: 'Tâhâ',
    21: 'Enbiyâ',
    22: 'Hac',
    23: 'Mü\'minûn',
    24: 'Nûr',
    25: 'Furkân',
    26: 'Şuarâ',
    27: 'Neml',
    28: 'Kasas',
    29: 'Ankebût',
    30: 'Rûm',
    31: 'Lokmân',
    32: 'Secde',
    33: 'Ahzâb',
    34: 'Sebe\'',
    35: 'Fâtır',
    36: 'Yâsîn',
    37: 'Sâffât',
    38: 'Sâd',
    39: 'Zümer',
    40: 'Mü\'min',
    41: 'Fussilet',
    42: 'Şûrâ',
    43: 'Zuhruf',
    44: 'Duhân',
    45: 'Câsiye',
    46: 'Ahkâf',
    47: 'Muhammed',
    48: 'Fetih',
    49: 'Hucurât',
    50: 'Kâf',
    51: 'Zâriyât',
    52: 'Tûr',
    53: 'Necm',
    54: 'Kamer',
    55: 'Rahmân',
    56: 'Vâkıa',
    57: 'Hadîd',
    58: 'Mücâdele',
    59: 'Haşr',
    60: 'Mümtehine',
    61: 'Saf',
    62: 'Cuma',
    63: 'Münâfikûn',
    64: 'Teğâbün',
    65: 'Talâk',
    66: 'Tahrîm',
    67: 'Mülk',
    68: 'Kalem',
    69: 'Hâkka',
    70: 'Meâric',
    71: 'Nûh',
    72: 'Cin',
    73: 'Müzzemmil',
    74: 'Müddessir',
    75: 'Kıyâmet',
    76: 'İnsân',
    77: 'Mürselât',
    78: 'Nebe\'',
    79: 'Nâziât',
    80: 'Abese',
    81: 'Tekvîr',
    82: 'İnfitâr',
    83: 'Mutaffifîn',
    84: 'İnşikâk',
    85: 'Burûc',
    86: 'Târık',
    87: 'A\'lâ',
    88: 'Gâşiye',
    89: 'Fecr',
    90: 'Beled',
    91: 'Şems',
    92: 'Leyl',
    93: 'Duhâ',
    94: 'İnşirâh',
    95: 'Tîn',
    96: 'Alak',
    97: 'Kadir',
    98: 'Beyyine',
    99: 'Zilzâl',
    100: 'Âdiyât',
    101: 'Kâria',
    102: 'Tekâsür',
    103: 'Asr',
    104: 'Hümeze',
    105: 'Fîl',
    106: 'Kureyş',
    107: 'Mâûn',
    108: 'Kevser',
    109: 'Kâfirûn',
    110: 'Nasr',
    111: 'Tebbet',
    112: 'İhlâs',
    113: 'Felak',
    114: 'Nâs',
  };

  /// Returns true if the normalized query explicitly references a Surah or Qur'anic passage.
  static bool containsSurahReference(String rawQuery) {
    final norm = _normalize(rawQuery);
    if (norm.contains('ayetel kursi') ||
        norm.contains('ayet el kursi') ||
        norm.contains('amenerrasulu') ||
        norm.contains('amener resulu')) {
      return true;
    }
    if (RegExp(r'\b\d{1,3}\s*[:/]\s*\d{1,3}\b').hasMatch(norm)) {
      return true;
    }
    final surah = _findSurahInQuery(norm);
    if (surah == null) return false;
    final words = norm.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    // Long unambiguous surah names or accompanied by sure/ayet/meal/number
    if (norm.contains('sure') ||
        norm.contains('ayet') ||
        norm.contains('meal') ||
        RegExp(r'\b\d{1,3}\b').hasMatch(norm)) {
      return true;
    }
    return words.any((w) => w.length >= 5 && _surahMap.containsKey(w));
  }

  static Future<String?> tryAnswer(String rawQuery) async {
    final norm = _normalize(rawQuery);

    // Special famous passages
    if (norm.contains('ayetel kursi') || norm.contains('ayet el kursi')) {
      return _fetchAyah(2, 255, extraNote: '*(Ayetlerin efendisi olarak bilinen Ayet-el Kürsî)*');
    }
    if (norm.contains('amenerrasulu') || norm.contains('amener resulu')) {
      final a1 = await _fetchAyah(2, 285);
      final a2 = await _fetchAyah(2, 286);
      if (a1 != null && a2 != null) {
        return '$a1\n\n---\n\n$a2';
      }
      return a1 ?? a2;
    }

    // 1. Numeric "surah:ayah" pattern (e.g. 2:255, 112/1)
    final numMatch = RegExp(r'\b(\d{1,3})\s*[:/]\s*(\d{1,3})\b').firstMatch(norm);
    if (numMatch != null) {
      final s = int.tryParse(numMatch.group(1)!) ?? 0;
      final a = int.tryParse(numMatch.group(2)!) ?? 0;
      if (s >= 1 && s <= 114 && a >= 1 && a <= 286) {
        return _fetchAyah(s, a);
      }
    }

    // 2. Named Surah + Ayah number (e.g. "Bakara 255", "Nisa suresi 103. ayet")
    final matchedSurah = _findSurahInQuery(norm);
    if (matchedSurah != null) {
      final ayahMatch = RegExp(r'\b(\d{1,3})\b').firstMatch(norm);
      if (ayahMatch != null) {
        final ayahNum = int.tryParse(ayahMatch.group(1)!) ?? 0;
        if (ayahNum >= 1 && ayahNum <= 286) {
          return _fetchAyah(matchedSurah, ayahNum);
        }
      }

      // 3. Full/Partial Surah Meal request
      final wantsSurahText = norm.contains('sure') ||
          norm.contains('meal') ||
          norm.contains('anlam') ||
          norm.contains('turkce') ||
          norm.contains('metni') ||
          norm.contains('okunusu');
      final asksOnlyVirtue = norm.contains('fazilet') && !norm.contains('meal') && !norm.contains('anlam');
      if (wantsSurahText && !asksOnlyVirtue) {
        return _fetchSurah(matchedSurah);
      }
    }

    // 4. Topic search in Qur'an (e.g. "Kur'an'da sabır hakkında ayet")
    final isQuranTopicQuery =
        norm.contains('kuran') || norm.contains('ayette') || norm.contains('ayetler');
    if (isQuranTopicQuery) {
      final keyword = _extractTurkishSearchKeyword(rawQuery);
      if (keyword != null && keyword.length >= 3) {
        return _searchQuranTopic(keyword);
      }
    }

    return null;
  }

  static int? _findSurahInQuery(String norm) {
    final words = norm.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    // Check two-word surah names first
    for (var i = 0; i < words.length - 1; i++) {
      final pair = '${words[i]} ${words[i + 1]}';
      if (_surahMap.containsKey(pair)) {
        return _surahMap[pair];
      }
    }
    // Then single-word surah names (avoid false match on common words like "cuma" if asking "cuma namazı")
    for (final w in words) {
      if (w == 'cuma' && norm.contains('namaz')) continue;
      if (w == 'hac' && !norm.contains('sure') && !norm.contains('meal')) continue;
      if (w == 'nur' && !norm.contains('sure') && !norm.contains('meal') && !norm.contains('ayet')) continue;
      if (w == 'asr' && !norm.contains('sure') && !norm.contains('meal') && !norm.contains('ayet')) continue;
      if (w == 'fil' && !norm.contains('sure') && !norm.contains('meal') && !norm.contains('ayet')) continue;
      if (w == 'kadir' && (norm.contains('gece') || norm.contains('kandil'))) continue;
      if (_surahMap.containsKey(w)) {
        return _surahMap[w];
      }
    }
    return null;
  }

  static Future<String?> _fetchAyah(
    int surah,
    int ayah, {
    String? extraNote,
  }) async {
    try {
      final url = Uri.parse(
        'https://api.alquran.cloud/v1/ayah/$surah:$ayah/editions/quran-uthmani,tr.diyanet',
      );
      final resp = await http.get(url).timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;

      final json = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      final data = json['data'] as List?;
      if (data == null || data.length < 2) return null;

      final arabicText = (data[0]['text'] as String? ?? '').trim();
      final turkishText = (data[1]['text'] as String? ?? '').trim();
      final surahTitle = _turkishSurahNames[surah] ?? 'Sure $surah';

      final buf = StringBuffer()
        ..writeln('📖 **$surahTitle Suresi, $ayah. Ayet (Diyanet Meali):**')
        ..writeln()
        ..writeln(arabicText)
        ..writeln()
        ..writeln('**Meali:**')
        ..write('"$turkishText"');
      if (extraNote != null) {
        buf
          ..writeln()
          ..writeln()
          ..write(extraNote);
      }
      return buf.toString();
    } catch (e) {
      debugPrint('QuranAiLookup _fetchAyah error: $e');
      return null;
    }
  }

  static Future<String?> _fetchSurah(int surah) async {
    try {
      final url = Uri.parse(
        'https://api.alquran.cloud/v1/surah/$surah/editions/quran-uthmani,tr.diyanet',
      );
      final resp = await http.get(url).timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;

      final json = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      final data = json['data'] as List?;
      if (data == null || data.length < 2) return null;

      final arabicAyahs = (data[0]['ayahs'] as List?) ?? const [];
      final turkishAyahs = (data[1]['ayahs'] as List?) ?? const [];
      if (turkishAyahs.isEmpty) return null;

      final total = turkishAyahs.length;
      final limit = total <= 10 ? total : 7;
      final surahTitle = _turkishSurahNames[surah] ?? 'Sure $surah';

      final buf = StringBuffer()
        ..writeln('📖 **$surahTitle Suresi ($total Ayet — Diyanet Meali):**')
        ..writeln();

      for (var i = 0; i < limit; i++) {
        final num = turkishAyahs[i]['numberInSurah'] ?? (i + 1);
        final tr = (turkishAyahs[i]['text'] as String? ?? '').trim();
        final ar = i < arabicAyahs.length
            ? (arabicAyahs[i]['text'] as String? ?? '').trim()
            : '';
        if (total <= 7 && ar.isNotEmpty) {
          buf.writeln('**$num.** $ar');
          buf.writeln('*"$tr"*');
        } else {
          buf.writeln('**$num.** $tr');
        }
        if (i < limit - 1) buf.writeln();
      }

      if (total > limit) {
        buf
          ..writeln()
          ..write(
            '*İlk $limit ayet gösterilmiştir. Surenin tamamını ($total ayet) Arapça metni ve sesli tilavetiyle **Kur\'an-ı Kerim** ekranından okuyabilirsiniz.*',
          );
      }

      return buf.toString().trim();
    } catch (e) {
      debugPrint('QuranAiLookup _fetchSurah error: $e');
      return null;
    }
  }

  static Future<String?> _searchQuranTopic(String turkishKeyword) async {
    try {
      final url = Uri.parse(
        'https://api.alquran.cloud/v1/search/${Uri.encodeComponent(turkishKeyword)}/all/tr.diyanet',
      );
      final resp = await http.get(url).timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;

      final json = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      final data = json['data'] as Map<String, dynamic>?;
      final matches = data?['matches'] as List?;
      if (matches == null || matches.isEmpty) return null;

      final count = data?['count'] ?? matches.length;
      final take = matches.length > 3 ? 3 : matches.length;
      final buf = StringBuffer()
        ..writeln('📖 **Kur\'an-ı Kerim\'de "$turkishKeyword" İle İlgili Ayetler ($count sonuçtan öne çıkanlar):**')
        ..writeln();

      for (var i = 0; i < take; i++) {
        final m = matches[i] as Map<String, dynamic>;
        final surahNum = (m['surah']?['number'] as int?) ?? 0;
        final surahName = _turkishSurahNames[surahNum] ??
            (m['surah']?['englishName'] as String? ?? 'Sure');
        final ayahNum = m['numberInSurah'] ?? '';
        final text = (m['text'] as String? ?? '').trim();
        buf.writeln('• **$surahName $ayahNum:** "$text"');
      }

      return buf.toString().trim();
    } catch (e) {
      debugPrint('QuranAiLookup _searchQuranTopic error: $e');
      return null;
    }
  }

  static String? _extractTurkishSearchKeyword(String rawQuery) {
    const stopwords = {
      'kuran',
      'kuranda',
      'kuran-ı',
      'kerimde',
      'kerim',
      'ayet',
      'ayetler',
      'ayetleri',
      'ayetlerde',
      'ayette',
      'hakkinda',
      'ile',
      'ilgili',
      'nedir',
      'neler',
      'nelerdir',
      'gecen',
      'geciyor',
      'var',
      'mi',
      'mu',
      'mı',
      'mü',
      'ne',
      'diyor',
      'buyuruyor',
      'hangi',
      'sure',
      'suresi',
      'bana',
      'goster',
      'bul',
      'soyle',
    };

    final lowerTurkish = rawQuery
        .replaceAll('İ', 'i')
        .replaceAll('I', 'ı')
        .toLowerCase()
        .replaceAll('\u0307', '');

    final tokens = lowerTurkish
        .replaceAll(RegExp(r"[^\p{L}\s]", unicode: true), ' ')
        .split(RegExp(r'\s+'))
        .where((t) => t.length >= 3 && !stopwords.contains(_normalize(t)))
        .toList();

    if (tokens.isEmpty) return null;
    tokens.sort((a, b) => b.length.compareTo(a.length));
    return tokens.first;
  }

  static String _normalize(String input) {
    return input
        .replaceAll('İ', 'i')
        .replaceAll('I', 'i')
        .replaceAll('ı', 'i')
        .replaceAll('Ç', 'c')
        .replaceAll('ç', 'c')
        .replaceAll('Ğ', 'g')
        .replaceAll('ğ', 'g')
        .replaceAll('Ö', 'o')
        .replaceAll('ö', 'o')
        .replaceAll('Ş', 's')
        .replaceAll('ş', 's')
        .replaceAll('Ü', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('Â', 'a')
        .replaceAll('â', 'a')
        .replaceAll('Î', 'i')
        .replaceAll('î', 'i')
        .replaceAll('Û', 'u')
        .replaceAll('û', 'u')
        .toLowerCase()
        .replaceAll('\u0307', '')
        .replaceAll(RegExp(r'[\?!,;\.\-\(\)\x27"]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
