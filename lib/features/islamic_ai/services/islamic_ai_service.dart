import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/ai_constants.dart';
import '../../../core/models/city_data.dart';
import '../../../core/models/location/coordinates_model.dart';
import '../../../core/models/location/prayer_time_model.dart';
import '../../../core/services/prayer_service.dart';
import '../models/chat_message.dart';
import 'islamic_knowledge_base.dart';
import 'quran_ai_lookup.dart';

class LivePrayerContext {
  final PrayerTimeModel? todayTimes;
  final List<PrayerTimeModel> monthlyTimes;
  final CoordinatesModel? coordinates;
  final String city;
  final String district;
  final String nextPrayerSlot;
  final String countdown;
  final String hijriDate;
  final DateTime? nowOverride;

  const LivePrayerContext({
    this.todayTimes,
    this.monthlyTimes = const [],
    this.coordinates,
    this.city = '',
    this.district = '',
    this.nextPrayerSlot = '',
    this.countdown = '',
    this.hijriDate = '',
    this.nowOverride,
  });
}

class IslamicAiService {
  static const String systemInstruction =
      'Sen Ezanım mobil uygulamasının İslami Rehber ve Danışman Yapay Zeka Asistanısın.\n'
      'KURALLAR:\n'
      '1. Kullanıcının sorduğu dini, fıkhi, itikadi, Kur\'an, hadis, siyer, dua veya ibadet sorusuna DOĞRUDAN, net ve anlaşılır Türkçe cevap ver.\n'
      '2. Cevapların Diyanet ve muteber Ehl-i Sünnet kaynaklarına uygun, saygılı ve kucaklayıcı olsun.\n'
      '3. İslam dini ve Ezanım uygulaması dışındaki konulara cevap verme.';

  static const Set<String> _stopwords = {
    'nedir',
    'neden',
    'nicin',
    'kim',
    'kime',
    'kimler',
    'kimlere',
    'hangi',
    'kac',
    'ne',
    'zaman',
    'mi',
    'mu',
    'midir',
    'mudur',
    'olur',
    'olmaz',
    'var',
    'yok',
    'ile',
    've',
    'veya',
    'icin',
    'gibi',
    'gore',
    'peki',
    'bu',
    'su',
    'o',
    'bir',
    'da',
    'de',
    'hakkinda',
    'bilgi',
    'ver',
    'verir',
    'misin',
    'misiniz',
    'anlat',
    'soyle',
    'dinde',
    'islamda',
    'caiz',
    'haram',
    'helal',
    'gunah',
    'bozar',
    'bozulur',
  };

  static const Map<String, String> _typoMap = {
    'nasl': 'nasil',
    'nsl': 'nasil',
    'nasi': 'nasil',
    'nsil': 'nasil',
    'klnr': 'kilinir',
    'kilnr': 'kilinir',
    'kilnir': 'kilinir',
    'klnir': 'kilinir',
    'klnar': 'kilinir',
    'nmz': 'namaz',
    'namz': 'namaz',
    'nmas': 'namaz',
    'orc': 'oruc',
    'orucm': 'oruc',
    'orucum': 'oruc',
    'tutlr': 'tutulur',
    'ttlr': 'tutulur',
    'tutulr': 'tutulur',
    'tutlur': 'tutulur',
    'abdst': 'abdest',
    'abdes': 'abdest',
    'apdest': 'abdest',
    'abdsti': 'abdesti',
    'alnr': 'alinir',
    'alnir': 'alinir',
    'alinr': 'alinir',
    'alnur': 'alinir',
    'gusl': 'gusul',
    'gsl': 'gusul',
    'gslm': 'gusul',
    'tymm': 'teyemmum',
    'teyemm': 'teyemmum',
    'yplr': 'yapilir',
    'yaplr': 'yapilir',
    'yapilr': 'yapilir',
    'yplir': 'yapilir',
    'edlr': 'edilir',
    'edilr': 'edilir',
    'edlir': 'edilir',
    'vrlr': 'verilir',
    'verlr': 'verilir',
    'verilr': 'verilir',
    'kslr': 'kesilir',
    'keslr': 'kesilir',
    'kesilr': 'kesilir',
    'cklr': 'cekilir',
    'ceklr': 'cekilir',
    'cekilr': 'cekilir',
    'bzr': 'bozar',
    'bozr': 'bozar',
    'bozrmu': 'bozar mi',
    'zkt': 'zekat',
    'zkat': 'zekat',
    'krbn': 'kurban',
    'kurbn': 'kurban',
    'zkrmtk': 'zikirmatik',
    'zikrmtk': 'zikirmatik',
    'zkr': 'zikir',
    'zikr': 'zikir',
    'kbl': 'kible',
    'kibl': 'kible',
    'sbh': 'sabah',
    'ogl': 'ogle',
    'iknd': 'ikindi',
    'aksm': 'aksam',
    'yts': 'yatsi',
    'isthr': 'istihare',
    'istihr': 'istihare',
    'tvb': 'tovbe',
    'tovb': 'tovbe',
    'nrd': 'nerede',
    'saatlri': 'saatleri',
    'saatlr': 'saatleri',
    'vaktlri': 'vakitleri',
    'vaktlr': 'vakitleri',
    'ezn': 'ezan',
    'iftr': 'iftar',
    'shr': 'sahur',
    'kact': 'kacta',
    'kct': 'kacta',
    'yarn': 'yarin',
    'yrn': 'yarin',
    'yarnin': 'yarinin',
    'yarinki': 'yarin',
    'yarinin': 'yarin',
    'oburgun': 'obur gun',
    'bgun': 'bugun',
    'bgn': 'bugun',
    'ayn': 'ayin',
  };

  /// Process the user question using zero-key multi-layer Islamic AI:
  /// greetings -> live prayer times -> app nav -> secular filter -> (optional env LLM) ->
  /// live Diyanet Kur'an -> 60+ topic weighted engine -> live Fetva.net & TR Wiki -> graceful fallback.
  Future<ChatMessage> answerQuestion(
    String query, {
    List<ChatMessage> history = const [],
    LivePrayerContext? prayerContext,
  }) async {
    final cleanQuery = _fixCommonTypos(_normalize(query));

    // ── 0. Short Greetings & Thanks Only ──────────────────────────────────────
    final greetingResponse = _checkShortGreeting(cleanQuery);
    if (greetingResponse != null) {
      return greetingResponse;
    }

    // ── 1a. Live Prayer Times Question (direct hours, tomorrow & city-aware) ──
    final recentHistory = _buildRecentHistory(history);
    final livePrayerAnswer = await _tryLivePrayerTimesAnswer(
      query,
      cleanQuery,
      prayerContext,
      recentHistory,
    );
    if (livePrayerAnswer != null) {
      return livePrayerAnswer;
    }

    // ── 1b. Smart In-App Navigation Intent ────────────────────────────────────
    final matchedFeature = _findMatchingFeature(cleanQuery);
    if (matchedFeature != null && _isPureNavigationRequest(cleanQuery)) {
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: matchedFeature.answer,
        isUser: false,
        timestamp: DateTime.now(),
        actionTitle: matchedFeature.actionTitle,
        actionType: matchedFeature.actionType,
        actionIcon: matchedFeature.actionIcon,
      );
    }

    // ── 2. Strict Islamic / App Scope Gate ────────────────────────────────────
    if (_isNonReligious(cleanQuery) ||
        !_hasIslamicOrAppIntent(query, cleanQuery, recentHistory)) {
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: IslamicKnowledgeBase.nonReligiousRejectionMessage,
        isUser: false,
        timestamp: DateTime.now(),
        isNotice: true,
      );
    }

    // ── 3. Silent Optional Build-Time Cloud LLM (only if --dart-define given) ─
    if (AiConstants.groqApiKey.trim().isNotEmpty) {
      final groqAnswer = await _tryGroq(query, recentHistory);
      if (groqAnswer != null && groqAnswer.trim().isNotEmpty) {
        return ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: groqAnswer.trim(),
          isUser: false,
          timestamp: DateTime.now(),
          actionTitle: matchedFeature?.actionTitle,
          actionType: matchedFeature?.actionType,
          actionIcon: matchedFeature?.actionIcon,
        );
      }
    }
    if (AiConstants.geminiApiKey.trim().isNotEmpty) {
      final geminiAnswer = await _tryCloudGemini(query, recentHistory);
      if (geminiAnswer != null && geminiAnswer.trim().isNotEmpty) {
        return ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: geminiAnswer.trim(),
          isUser: false,
          timestamp: DateTime.now(),
          actionTitle: matchedFeature?.actionTitle,
          actionType: matchedFeature?.actionType,
          actionIcon: matchedFeature?.actionIcon,
        );
      }
    }

    // ── 4. Live Free Diyanet Kur'an Engine ────────────────────────────────────
    final asksAyetelKursiVirtue =
        cleanQuery.contains('ayetel kursi') && cleanQuery.contains('fazilet');
    if (!asksAyetelKursiVirtue) {
      final quranAnswer = await QuranAiLookup.tryAnswer(query);
      if (quranAnswer != null && quranAnswer.trim().isNotEmpty) {
        return ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: quranAnswer.trim(),
          isUser: false,
          timestamp: DateTime.now(),
          actionTitle: 'Kur\'an-ı Kerim\'e Git',
          actionType: 'quran',
          actionIcon: Icons.menu_book_rounded,
        );
      }
    }

    // ── 5. Smart Weighted Local Islamic Knowledge Engine (60+ Topics) ─────────
    final effectiveCleanQuery = _withFollowUpContext(cleanQuery, recentHistory);
    final scored = _scoreKnowledgeBase(effectiveCleanQuery);

    if (scored.topic != null &&
        scored.score >= 6.5 &&
        (scored.kwScore >= 2.2 || scored.titleScore >= 3.0)) {
      final topic = scored.topic!;
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: topic.answer,
        isUser: false,
        timestamp: DateTime.now(),
        actionTitle: topic.actionTitle ?? matchedFeature?.actionTitle,
        actionType: topic.actionType ?? matchedFeature?.actionType,
        actionIcon: topic.actionIcon ?? matchedFeature?.actionIcon,
      );
    }

    // ── 6. Live Zero-Key Fetva.net & Turkish Wikipedia Lookup ─────────────────
    final liveFetva = await _tryFetvaNet(query);
    if (liveFetva != null && liveFetva.trim().isNotEmpty) {
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: liveFetva.trim(),
        isUser: false,
        timestamp: DateTime.now(),
        actionTitle: matchedFeature?.actionTitle,
        actionType: matchedFeature?.actionType,
        actionIcon: matchedFeature?.actionIcon,
      );
    }

    final liveWiki = await _tryTurkishWikipedia(query);
    if (liveWiki != null && liveWiki.trim().isNotEmpty) {
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: liveWiki.trim(),
        isUser: false,
        timestamp: DateTime.now(),
        actionTitle: matchedFeature?.actionTitle,
        actionType: matchedFeature?.actionType,
        actionIcon: matchedFeature?.actionIcon,
      );
    }

    // ── 7. Best Partial Local Match or Graceful Islamic Guidance Fallback ─────
    if (scored.topic != null &&
        scored.score >= 5.0 &&
        scored.kwScore >= 2.2) {
      final topic = scored.topic!;
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: topic.answer,
        isUser: false,
        timestamp: DateTime.now(),
        actionTitle: topic.actionTitle ?? matchedFeature?.actionTitle,
        actionType: topic.actionType ?? matchedFeature?.actionType,
        actionIcon: topic.actionIcon ?? matchedFeature?.actionIcon,
      );
    }

    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: _gracefulFallback(matchedFeature),
      isUser: false,
      timestamp: DateTime.now(),
      actionTitle: matchedFeature?.actionTitle,
      actionType: matchedFeature?.actionType,
      actionIcon: matchedFeature?.actionIcon,
    );
  }

  bool _wasRecentPrayerTimesChat(List<ChatMessage> recentHistory) {
    if (recentHistory.isEmpty) return false;
    final tail = recentHistory.length > 4
        ? recentHistory.sublist(recentHistory.length - 4)
        : recentHistory;
    for (final msg in tail.reversed) {
      final norm = _fixCommonTypos(_normalize(msg.text));
      if (msg.isUser) {
        if (norm.contains('ezan') ||
            norm.contains('vakit') ||
            norm.contains('imsak') ||
            norm.contains('iftar') ||
            norm.contains('sahur')) {
          return true;
        }
      } else {
        if (norm.contains('ezan saatleri') ||
            norm.contains('namaz vakitleri') ||
            norm.contains('siradaki vakit') ||
            norm.contains('imsak:') ||
            norm.contains('imsak ') && norm.contains('yatsi ') ||
            norm.contains('canli ezan')) {
          return true;
        }
      }
    }
    return false;
  }

  Future<ChatMessage?> _tryLivePrayerTimesAnswer(
    String rawQuery,
    String cleanQuery,
    LivePrayerContext? prayerContext,
    List<ChatMessage> recentHistory,
  ) async {
    // Let explicit module navigation ("imsakiye nerede", "ana sayfa") route as navigation
    const explicitNavCues = [
      'nerede',
      'nerde',
      'ekrani',
      'modulu',
      'sayfasi',
      'hangi sekme',
    ];
    if (explicitNavCues.any((cue) => cleanQuery.contains(cue))) {
      return null;
    }

    // Do not hijack fiqh / how-to / rekat questions
    const fiqhBlockers = [
      'nasil kilinir',
      'kilinisi',
      'kac rekat',
      'rekat',
      'farzi',
      'farzlari',
      'sunneti',
      'sunnetini',
      'sahura kalkmadan',
      'kerahat',
      'bozar',
      'bozulur',
      'kazasi',
      'kaza namazi',
      'kaza borcu',
      'nedir',
      'sure',
      'ayet',
      'orucluyken',
    ];
    if (fiqhBlockers.any((b) => cleanQuery.contains(b))) {
      return null;
    }

    final words =
        cleanQuery.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

    // Check if user explicitly requested another Turkish city in the question
    Map<String, dynamic>? explicitCityData;
    for (final p in CityData.turkeyProvinces) {
      final normProvince = _normalize(p['city'].toString());
      if (words.contains(normProvince) ||
          (normProvince.contains(' ') && cleanQuery.contains(normProvince))) {
        explicitCityData = p;
        break;
      }
    }

    const prayerTerms = [
      'ezan',
      'ezana',
      'ezani',
      'namaz',
      'namaza',
      'namazi',
      'vakit',
      'vakti',
      'vakitler',
      'vakitleri',
      'imsak',
      'imsaka',
      'gunes',
      'ogle',
      'ogleye',
      'ikindi',
      'ikindiye',
      'aksam',
      'aksama',
      'yatsi',
      'yatsiya',
      'iftar',
      'iftara',
      'sahur',
      'sahura',
      'sabah',
      'sabaha',
    ];
    const timeTerms = [
      'saat',
      'saati',
      'saatleri',
      'vakit',
      'vakti',
      'vakitler',
      'vakitleri',
      'kacta',
      'kac',
      'ne zaman',
      'kaldi',
      'siradaki',
      'bugun',
      'bugunku',
      'yarin',
      'yarinin',
      'yarinki',
      'obur',
      'haftaya',
    ];

    final hasPrayerTerm = words.any((w) =>
        prayerTerms.contains(w) ||
        (w.length >= 4 &&
            prayerTerms.any((pt) => _fuzzyTokenMatches(w, pt))));
    final hasTimeTerm = timeTerms.any((tt) => cleanQuery.contains(tt)) ||
        words.any((w) =>
            w.length >= 4 &&
            timeTerms.any((tt) => !tt.contains(' ') && _fuzzyTokenMatches(w, tt)));

    final isBareSchedulePhrase = cleanQuery == 'vakitler' ||
        cleanQuery == 'ezan saatleri' ||
        cleanQuery == 'namaz vakitleri' ||
        cleanQuery == 'ezan vakitleri' ||
        cleanQuery == 'namaz saatleri';

    final baseNow = prayerContext?.nowOverride ?? DateTime.now();
    final parsedDate = _parseRequestedTargetDate(rawQuery, cleanQuery, baseNow);
    final hasExplicitFutureDate = parsedDate.isExplicitDate;

    const allowedBareDateWords = {
      'yarin',
      'bugun',
      'obur',
      'ertesi',
      'gun',
      'sonra',
      'haftaya',
      'ayin',
      'icin',
      'in',
      'peki',
      'ya',
      'bir',
      'de',
      'da',
      'u',
      'i',
      'si',
      'su',
      'ocak',
      'subat',
      'mart',
      'nisan',
      'mayis',
      'haziran',
      'temmuz',
      'agustos',
      'eylul',
      'ekim',
      'kasim',
      'aralik',
      'biri',
      'birinci',
      'ikisi',
      'iki',
      'ucu',
      'uc',
      'dordu',
      'dort',
      'besi',
      'bes',
      'altisi',
      'alti',
      'yedisi',
      'yedi',
      'sekizi',
      'sekiz',
      'dokuzu',
      'dokuz',
      'onu',
      'on',
      'yirmisi',
      'yirmi',
      'otuzu',
      'otuz',
      'saat',
      'saati',
      'saatleri',
      'kac',
      'kacta',
      'ne',
      'zaman',
      'mi',
      'mu',
      'olacak',
      'vakit',
      'vakti',
      'vakitleri',
      'ezan',
      'ezani',
      'namaz',
      'namazi',
      'pazartesi',
      'sali',
      'carsamba',
      'persembe',
      'cuma',
      'cumartesi',
      'pazar',
      'imsak',
      'gunes',
      'ogle',
      'ikindi',
      'aksam',
      'yatsi',
      'iftar',
      'sahur',
      'sabah',
    };
    final cityWords = explicitCityData != null
        ? _normalize(explicitCityData['city'].toString())
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .toSet()
        : const <String>{};

    final isNotNonReligious = !_isNonReligious(cleanQuery);
    final isBareDatePrayerRequest = isNotNonReligious &&
        hasExplicitFutureDate &&
        words.isNotEmpty &&
        words.length <= 6 &&
        words.every((w) =>
            allowedBareDateWords.contains(w) ||
            cityWords.contains(w) ||
            RegExp(r'^\d{1,2}(?:u|i|si|su|nci|inci|uncu)?$').hasMatch(w) ||
            RegExp(r'^20\d{2}$').hasMatch(w));

    final isPrayerHistoryFollowUp = isNotNonReligious &&
        _wasRecentPrayerTimesChat(recentHistory) &&
        words.isNotEmpty &&
        words.length <= 6 &&
        (hasExplicitFutureDate ||
            cleanQuery.contains('bugun') ||
            hasPrayerTerm ||
            explicitCityData != null);

    if (!isBareSchedulePhrase &&
        !(hasPrayerTerm && hasTimeTerm) &&
        !isBareDatePrayerRequest &&
        !isPrayerHistoryFollowUp) {
      return null;
    }

    final dayOffset = parsedDate.dayOffset;
    final targetDate = parsedDate.date;

    final contextCity = prayerContext?.city.trim() ?? '';
    final isCustomCity = explicitCityData != null &&
        _normalize(explicitCityData['city'].toString()) !=
            _normalize(contextCity);

    final targetCity = explicitCityData != null
        ? explicitCityData['city'].toString()
        : contextCity;
    final targetDistrict =
        isCustomCity ? '' : (prayerContext?.district.trim() ?? '');

    CoordinatesModel? targetCoords;
    if (explicitCityData != null) {
      targetCoords = CoordinatesModel(
        latitude: (explicitCityData['lat'] as num).toDouble(),
        longitude: (explicitCityData['lon'] as num).toDouble(),
      );
    } else if (prayerContext?.coordinates != null) {
      targetCoords = prayerContext!.coordinates;
    } else if (targetCity.isNotEmpty) {
      final fallbackCityMap = CityData.getCoordinatesForCity(targetCity);
      targetCoords = CoordinatesModel(
        latitude: (fallbackCityMap['lat'] as num).toDouble(),
        longitude: (fallbackCityMap['lon'] as num).toDouble(),
      );
    }

    // Resolve prayer times for targetDate + targetCity
    PrayerTimeModel? times;
    if (!isCustomCity && dayOffset == 0 && prayerContext?.todayTimes != null) {
      times = prayerContext!.todayTimes;
    } else if (!isCustomCity && prayerContext != null) {
      for (final m in prayerContext.monthlyTimes) {
        if (m.date.year == targetDate.year &&
            m.date.month == targetDate.month &&
            m.date.day == targetDate.day) {
          times = m;
          break;
        }
      }
    }

    if (times == null && targetCoords != null) {
      if (Hive.isBoxOpen('prayerTimesBox')) {
        try {
          times = await PrayerService().getDailyPrayerTimes(
            coords: targetCoords,
            city: targetCity.isNotEmpty ? targetCity : 'Konumunuz',
            date: targetDate,
          );
        } catch (_) {}
      }
      times ??= PrayerService().calculateDailyPrayerTimesFallback(
        targetCoords,
        targetDate,
      );
    }

    if (times == null) {
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: '🕌 **Canlı Ezan Saatleri:**\n\n'
            'Konumunuza göre Diyanet namaz vakitlerine ve sıradaki vakte kalan geri sayım sayacına **Ana Sayfa** ekranından canlı olarak ulaşabilirsiniz.',
        isUser: false,
        timestamp: DateTime.now(),
        actionTitle: 'Ana Sayfaya Git',
        actionType: 'home',
        actionIcon: Icons.home_rounded,
      );
    }

    final resolvedTimes = times;

    String fmt(DateTime dt) =>
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    String? buildHighlight(String q) {
      if (q.contains('aksam') || q.contains('iftar')) {
        return '🌆 **Akşam (İftar) Vakti:** **${fmt(resolvedTimes.maghrib)}**';
      } else if (q.contains('imsak') ||
          q.contains('sahur') ||
          q.contains('sabah')) {
        return '🌙 **İmsak (Sahur / Sabah) Vakti:** **${fmt(resolvedTimes.imsak)}** *(Güneş doğuşu: ${fmt(resolvedTimes.sunrise)})*';
      } else if (q.contains('gunes')) {
        return '🌅 **Güneş Vakti:** **${fmt(resolvedTimes.sunrise)}**';
      } else if (q.contains('ogle') || q.contains('cuma')) {
        return '☀️ **Öğle Vakti:** **${fmt(resolvedTimes.dhuhr)}**';
      } else if (q.contains('ikindi')) {
        return '🌤️ **İkindi Vakti:** **${fmt(resolvedTimes.asr)}**';
      } else if (q.contains('yatsi')) {
        return '🌌 **Yatsı Vakti:** **${fmt(resolvedTimes.isha)}**';
      }
      return null;
    }

    String? highlightLine = buildHighlight(cleanQuery);
    if (highlightLine == null && isPrayerHistoryFollowUp) {
      final prevUser = recentHistory.reversed
          .where((m) => m.isUser)
          .cast<ChatMessage?>()
          .firstWhere((_) => true, orElse: () => null);
      if (prevUser != null) {
        final prevClean = _fixCommonTypos(_normalize(prevUser.text));
        if (!prevClean.contains('ezan saatleri') &&
            !prevClean.contains('namaz vakitleri') &&
            !prevClean.contains('vakitler')) {
          highlightLine = buildHighlight(prevClean);
        }
      }
    }

    final displayCity = targetCity.isNotEmpty ? targetCity : 'Konumunuz';
    final locationLabel = (targetDistrict.isNotEmpty &&
            _normalize(targetDistrict) != _normalize(displayCity) &&
            targetDistrict.toLowerCase() != 'merkez')
        ? '$displayCity ($targetDistrict)'
        : displayCity;

    final dateStr =
        '${targetDate.day.toString().padLeft(2, '0')}.${targetDate.month.toString().padLeft(2, '0')}.${targetDate.year}';

    final String titlePrefix;
    if (dayOffset == 0) {
      titlePrefix = '$locationLabel İçin Bugünkü Ezan Saatleri ($dateStr)';
    } else if (dayOffset == 1) {
      titlePrefix = '$locationLabel İçin Yarınki Ezan Saatleri ($dateStr)';
    } else if (dayOffset == 2) {
      titlePrefix = '$locationLabel İçin Öbür Günkü Ezan Saatleri ($dateStr)';
    } else {
      titlePrefix = '$locationLabel İçin $dateStr Tarihli Ezan Saatleri';
    }

    final hijri =
        (!isCustomCity && dayOffset == 0) ? (prayerContext?.hijriDate.trim() ?? '') : '';
    final headerNote = hijri.isNotEmpty ? ' *($hijri)*' : '';

    final buf = StringBuffer()
      ..writeln('🕌 **$titlePrefix:**$headerNote')
      ..writeln();

    if (highlightLine != null) {
      buf
        ..writeln(highlightLine)
        ..writeln();
    }

    buf
      ..writeln('• **İmsak:** ${fmt(times.imsak)}')
      ..writeln('• **Güneş:** ${fmt(times.sunrise)}')
      ..writeln('• **Öğle:** ${fmt(times.dhuhr)}')
      ..writeln('• **İkindi:** ${fmt(times.asr)}')
      ..writeln('• **Akşam:** ${fmt(times.maghrib)}')
      ..writeln('• **Yatsı:** ${fmt(times.isha)}');

    if (dayOffset == 0 && !isCustomCity) {
      final nextSlot = _slotToTurkish(prayerContext?.nextPrayerSlot ?? '');
      final countdown = prayerContext?.countdown.trim() ?? '';
      if (nextSlot.isNotEmpty) {
        final cdText = countdown.isNotEmpty ? ' *(Kalan: $countdown)*' : '';
        buf
          ..writeln()
          ..write('⏳ **Sıradaki Vakit:** $nextSlot$cdText');
      }
    }

    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: buf.toString().trim(),
      isUser: false,
      timestamp: DateTime.now(),
      actionTitle: 'Ana Sayfaya Git',
      actionType: 'home',
      actionIcon: Icons.home_rounded,
    );
  }

  DateTime _clampDayToMonth(int year, int month, int day) {
    final maxDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, day.clamp(1, maxDay));
  }

  int _daysBetweenDates(DateTime base, DateTime target) {
    final uBase = DateTime.utc(base.year, base.month, base.day);
    final uTarget = DateTime.utc(target.year, target.month, target.day);
    return uTarget.difference(uBase).inDays;
  }

  ({DateTime date, int dayOffset, bool isExplicitDate}) _parseRequestedTargetDate(
    String rawQuery,
    String cleanQuery,
    DateTime now,
  ) {
    final today = DateTime(now.year, now.month, now.day);

    // 1. DD.MM.YYYY / DD/MM/YYYY / DD.MM on rawQuery
    final slashOrDot = RegExp(
      r'\b(\d{1,2})[\.\/](\d{1,2})(?:[\.\/](20\d{2}))?\b',
    ).firstMatch(rawQuery);
    if (slashOrDot != null) {
      final d = int.tryParse(slashOrDot.group(1)!) ?? 0;
      final m = int.tryParse(slashOrDot.group(2)!) ?? 0;
      final explicitYear = slashOrDot.group(3) != null
          ? int.tryParse(slashOrDot.group(3)!)
          : null;
      if (d >= 1 && d <= 31 && m >= 1 && m <= 12) {
        var year = explicitYear ?? now.year;
        var candidate = _clampDayToMonth(year, m, d);
        if (explicitYear == null && _daysBetweenDates(today, candidate) < -30) {
          candidate = _clampDayToMonth(year + 1, m, d);
        }
        return (
          date: candidate,
          dayOffset: _daysBetweenDates(today, candidate),
          isExplicitDate: true,
        );
      }
    }

    // 2. Day + Turkish Month Name ("10 Aralık", "10 aralik 2026", "on aralik")
    const monthMap = {
      'ocak': 1,
      'subat': 2,
      'mart': 3,
      'nisan': 4,
      'mayis': 5,
      'haziran': 6,
      'temmuz': 7,
      'agustos': 8,
      'eylul': 9,
      'ekim': 10,
      'kasim': 11,
      'aralik': 12,
    };
    final digitMonth = RegExp(
      r'\b(\d{1,2})\s+(ocak|subat|mart|nisan|mayis|haziran|temmuz|agustos|eylul|ekim|kasim|aralik)(?:\s+(20\d{2}))?\b',
    ).firstMatch(cleanQuery);
    if (digitMonth != null) {
      final d = int.tryParse(digitMonth.group(1)!) ?? 0;
      final m = monthMap[digitMonth.group(2)!] ?? 0;
      final explicitYear = digitMonth.group(3) != null
          ? int.tryParse(digitMonth.group(3)!)
          : null;
      if (d >= 1 && d <= 31 && m >= 1 && m <= 12) {
        final year = explicitYear ?? now.year;
        var candidate = _clampDayToMonth(year, m, d);
        if (explicitYear == null && _daysBetweenDates(today, candidate) < -30) {
          candidate = _clampDayToMonth(year + 1, m, d);
        }
        return (
          date: candidate,
          dayOffset: _daysBetweenDates(today, candidate),
          isExplicitDate: true,
        );
      }
    }

    const spokenDaysOrdered = <MapEntry<String, int>>[
      MapEntry('otuz bir', 31),
      MapEntry('yirmi dokuz', 29),
      MapEntry('yirmi sekiz', 28),
      MapEntry('yirmi yedi', 27),
      MapEntry('yirmi alti', 26),
      MapEntry('yirmi bes', 25),
      MapEntry('yirmi dort', 24),
      MapEntry('yirmi dordu', 24),
      MapEntry('yirmi uc', 23),
      MapEntry('yirmi ucu', 23),
      MapEntry('yirmi iki', 22),
      MapEntry('yirmi ikisi', 22),
      MapEntry('yirmi bir', 21),
      MapEntry('yirmi biri', 21),
      MapEntry('on dokuz', 19),
      MapEntry('on sekiz', 18),
      MapEntry('on yedi', 17),
      MapEntry('on alti', 16),
      MapEntry('on bes', 15),
      MapEntry('on dort', 14),
      MapEntry('on dordu', 14),
      MapEntry('on uc', 13),
      MapEntry('on ucu', 13),
      MapEntry('on iki', 12),
      MapEntry('on ikisi', 12),
      MapEntry('on bir', 11),
      MapEntry('on biri', 11),
      MapEntry('otuzu', 30),
      MapEntry('otuz', 30),
      MapEntry('yirmisi', 20),
      MapEntry('yirmi', 20),
      MapEntry('dokuzu', 9),
      MapEntry('dokuz', 9),
      MapEntry('sekizi', 8),
      MapEntry('sekiz', 8),
      MapEntry('yedisi', 7),
      MapEntry('yedi', 7),
      MapEntry('altisi', 6),
      MapEntry('alti', 6),
      MapEntry('besi', 5),
      MapEntry('bes', 5),
      MapEntry('dordu', 4),
      MapEntry('dort', 4),
      MapEntry('ucu', 3),
      MapEntry('uc', 3),
      MapEntry('ikisi', 2),
      MapEntry('iki', 2),
      MapEntry('biri', 1),
      MapEntry('birinci', 1),
      MapEntry('bir', 1),
      MapEntry('onu', 10),
      MapEntry('on', 10),
    ];

    for (final entry in monthMap.entries) {
      for (final dayEntry in spokenDaysOrdered) {
        if (RegExp('\\b${dayEntry.key}(?:u|i|si|su)?\\s+${entry.key}\\b')
            .hasMatch(cleanQuery)) {
          var candidate = _clampDayToMonth(now.year, entry.value, dayEntry.value);
          if (_daysBetweenDates(today, candidate) < -30) {
            candidate =
                _clampDayToMonth(now.year + 1, entry.value, dayEntry.value);
          }
          return (
            date: candidate,
            dayOffset: _daysBetweenDates(today, candidate),
            isExplicitDate: true,
          );
        }
      }
    }

    // 3. "ayın 10'u", "ayın 10 u", "ayın onu", "ayn 10"
    final ayinDigit = RegExp(
      r'\bayin\s+(\d{1,2})(?:u|i|si|su|nci|inci|uncu)?\b',
    ).firstMatch(cleanQuery);
    if (ayinDigit != null) {
      final d = int.tryParse(ayinDigit.group(1)!) ?? 0;
      if (d >= 1 && d <= 31) {
        var candidate = _clampDayToMonth(now.year, now.month, d);
        if (d < now.day) {
          candidate = _clampDayToMonth(now.year, now.month + 1, d);
        }
        return (
          date: candidate,
          dayOffset: _daysBetweenDates(today, candidate),
          isExplicitDate: true,
        );
      }
    }

    if (cleanQuery.contains('ayin')) {
      for (final dayEntry in spokenDaysOrdered) {
        if (RegExp('\\bayin\\s+${dayEntry.key}(?:u|i|si|su)?\\b')
            .hasMatch(cleanQuery)) {
          final d = dayEntry.value;
          var candidate = _clampDayToMonth(now.year, now.month, d);
          if (d < now.day) {
            candidate = _clampDayToMonth(now.year, now.month + 1, d);
          }
          return (
            date: candidate,
            dayOffset: _daysBetweenDates(today, candidate),
            isExplicitDate: true,
          );
        }
      }
    }

    // 4. Relative day cues & weekdays
    if (cleanQuery.contains('obur gun') || cleanQuery.contains('ertesi gun')) {
      return (
        date: today.add(const Duration(days: 2)),
        dayOffset: 2,
        isExplicitDate: true,
      );
    }
    if (cleanQuery.contains('yarin')) {
      return (
        date: today.add(const Duration(days: 1)),
        dayOffset: 1,
        isExplicitDate: true,
      );
    }
    final daysLater =
        RegExp(r'\b(\d{1,2})\s*gun\s*sonra\b').firstMatch(cleanQuery);
    if (daysLater != null) {
      final count = (int.tryParse(daysLater.group(1)!) ?? 1).clamp(1, 30);
      return (
        date: today.add(Duration(days: count)),
        dayOffset: count,
        isExplicitDate: true,
      );
    }
    if (cleanQuery.contains('haftaya') ||
        cleanQuery.contains('bir hafta sonra')) {
      return (
        date: today.add(const Duration(days: 7)),
        dayOffset: 7,
        isExplicitDate: true,
      );
    }

    const weekdayMap = {
      'pazartesi': DateTime.monday,
      'sali': DateTime.tuesday,
      'carsamba': DateTime.wednesday,
      'persembe': DateTime.thursday,
      'cuma': DateTime.friday,
      'cumartesi': DateTime.saturday,
      'pazar': DateTime.sunday,
    };
    final words = cleanQuery.split(RegExp(r'\s+'));
    for (final entry in weekdayMap.entries) {
      if (words.contains(entry.key)) {
        var delta = (entry.value - now.weekday + 7) % 7;
        if (delta == 0) delta = 7;
        return (
          date: today.add(Duration(days: delta)),
          dayOffset: delta,
          isExplicitDate: true,
        );
      }
    }

    return (date: today, dayOffset: 0, isExplicitDate: false);
  }

  String _slotToTurkish(String slot) {
    switch (slot.toLowerCase().trim()) {
      case 'imsak':
      case 'fajr':
        return 'İmsak';
      case 'sunrise':
        return 'Güneş';
      case 'dhuhr':
        return 'Öğle';
      case 'asr':
        return 'İkindi';
      case 'maghrib':
        return 'Akşam';
      case 'isha':
        return 'Yatsı';
      default:
        return slot;
    }
  }

  String _withFollowUpContext(
    String cleanQuery,
    List<ChatMessage> recentHistory,
  ) {
    if (recentHistory.isEmpty) return cleanQuery;

    final words =
        cleanQuery.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    const followUpConnectors = {
      'peki',
      'bunun',
      'onun',
      'bunda',
      'onda',
      'devam',
      'detay',
      'ornek',
      'acikla',
      'safii',
      'hanefi',
      'maliki',
      'hanbeli',
      'kefaret',
    };
    const standaloneTopics = {
      'ezan',
      'saatleri',
      'saati',
      'vakitleri',
      'vakti',
      'abdest',
      'gusul',
      'teyemmum',
      'oruc',
      'zekat',
      'kurban',
      'hac',
      'umre',
      'kible',
      'zikirmatik',
      'nikah',
      'kripto',
      'faiz',
      'istihare',
      'cenaze',
      'cuma',
      'teravih',
      'vitir',
      'teheccud',
    };

    final hasConnector = words.any((w) => followUpConnectors.contains(w));
    final hasStandaloneTopic = words.any((w) => standaloneTopics.contains(w));

    if (hasConnector && !hasStandaloneTopic) {
      final lastUser = recentHistory.lastWhere(
        (m) => m.isUser,
        orElse: () => recentHistory.last,
      );
      final prevNorm = _fixCommonTypos(_normalize(lastUser.text));
      if (prevNorm.isNotEmpty) {
        return '$cleanQuery $prevNorm';
      }
    }
    return cleanQuery;
  }

  ({
    IslamicTopicResponse? topic,
    double score,
    double kwScore,
    double titleScore,
  }) _scoreKnowledgeBase(String cleanQuery) {
    final queryTokens = _meaningfulTokens(cleanQuery);
    IslamicTopicResponse? bestTopic;
    double bestScore = 0;
    double bestTopicKwScore = 0;
    double bestTopicTitleScore = 0;

    for (final topic in IslamicKnowledgeBase.religiousTopics) {
      double bestKwScore = 0;
      for (final kw in topic.keywords) {
        final normKw = _normalize(kw);
        if (normKw.isEmpty) continue;
        double kwScore = 0;
        if (cleanQuery == normKw) {
          kwScore = 16;
        } else if (cleanQuery.contains(normKw)) {
          kwScore = normKw.contains(' ') ? 11 : 5.5;
        } else {
          final kwTokens = _meaningfulTokens(normKw);
          if (kwTokens.length >= 2 &&
              kwTokens.every((t) =>
                  queryTokens.any((qt) => _fuzzyTokenMatches(qt, t)))) {
            kwScore = 10.0;
          } else {
            for (final t in kwTokens) {
              if (queryTokens.any((qt) => _fuzzyTokenMatches(qt, t))) {
                kwScore += 2.2;
              } else if (t.length >= 4 &&
                  queryTokens.any((qt) => qt.contains(t) || t.contains(qt))) {
                kwScore += 1.2;
              }
            }
          }
        }
        if (kwScore > bestKwScore) {
          bestKwScore = kwScore;
        }
      }

      double titleScore = 0;
      final titleTokens = _meaningfulTokens(_normalize(topic.title));
      for (final t in titleTokens) {
        if (queryTokens.any((qt) => _fuzzyTokenMatches(qt, t))) {
          titleScore += 3.0;
        } else if (t.length >= 4 &&
            queryTokens.any((qt) => qt.contains(t) || t.contains(qt))) {
          titleScore += 1.5;
        }
      }

      double bodyScore = 0;
      if (queryTokens.isNotEmpty) {
        final normBody = _normalize(topic.answer);
        var bodyHits = 0;
        for (final qt in queryTokens) {
          if (qt.length >= 4 && normBody.contains(qt)) {
            bodyHits++;
          }
        }
        bodyScore = (bodyHits > 4 ? 4 : bodyHits) * 1.0;
      }

      final score = bestKwScore + titleScore + bodyScore;
      if (score > bestScore) {
        bestScore = score;
        bestTopic = topic;
        bestTopicKwScore = bestKwScore;
        bestTopicTitleScore = titleScore;
      }
    }

    return (
      topic: bestTopic,
      score: bestScore,
      kwScore: bestTopicKwScore,
      titleScore: bestTopicTitleScore,
    );
  }

  static String _fixCommonTypos(String cleanQuery) {
    if (cleanQuery.isEmpty) return cleanQuery;
    final words = cleanQuery.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return words.map((w) => _typoMap[w] ?? w).join(' ');
  }

  static String _consonantSkeleton(String word) {
    return word.replaceAll(RegExp(r'[aeiou]'), '');
  }

  static int _editDistance(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    var prev = List<int>.generate(b.length + 1, (j) => j);
    var curr = List<int>.filled(b.length + 1, 0);

    for (var i = 1; i <= a.length; i++) {
      curr[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        final del = prev[j] + 1;
        final ins = curr[j - 1] + 1;
        final sub = prev[j - 1] + cost;
        curr[j] = del < ins ? (del < sub ? del : sub) : (ins < sub ? ins : sub);
      }
      final tmp = prev;
      prev = curr;
      curr = tmp;
    }
    return prev[b.length];
  }

  static bool _fuzzyTokenMatches(String queryToken, String targetToken) {
    if (queryToken == targetToken) return true;
    if (queryToken.length >= 4 &&
        targetToken.length >= 4 &&
        _editDistance(queryToken, targetToken) <= 1) {
      return true;
    }
    if (queryToken.length >= 5 &&
        targetToken.length >= 6 &&
        _editDistance(queryToken, targetToken) <= 2) {
      return true;
    }
    final skQ = _consonantSkeleton(queryToken);
    final skT = _consonantSkeleton(targetToken);
    if (skQ.length >= 3 && skQ == skT) {
      return true;
    }
    return false;
  }

  List<String> _meaningfulTokens(String normalizedText) {
    return normalizedText
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 3 && !_stopwords.contains(w))
        .toList();
  }

  List<ChatMessage> _buildRecentHistory(List<ChatMessage> history) {
    final filtered = history
        .where((m) => m.id != 'welcome' && !m.isNotice && m.text.trim().isNotEmpty)
        .toList();
    if (filtered.length <= 8) return filtered;
    return filtered.sublist(filtered.length - 8);
  }

  IslamicTopicResponse? _findMatchingFeature(String cleanQuery) {
    IslamicTopicResponse? bestFeature;
    int bestKwLength = 0;
    for (final feature in IslamicKnowledgeBase.inAppFeatures) {
      for (final kw in feature.keywords) {
        final normalizedKw = _normalize(kw);
        if (cleanQuery.contains(normalizedKw) &&
            normalizedKw.length > bestKwLength) {
          bestKwLength = normalizedKw.length;
          bestFeature = feature;
        }
      }
    }
    return bestFeature;
  }

  bool _isPureNavigationRequest(String cleanQuery) {
    const navCues = [
      'nerede',
      'nerde',
      'nasil ac',
      'nasil gid',
      'bulamadim',
      'hangi sekme',
      'ekrani',
      'modulu',
      'sayfasi',
      'goster',
      'uygulamada',
      'acilir',
      'kisa yol',
      'kisayol',
    ];
    for (final cue in navCues) {
      if (cleanQuery.contains(cue)) return true;
    }

    final words =
        cleanQuery.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.length <= 2) {
      const questionMarkers = [
        'mi',
        'mu',
        'ne',
        'nedir',
        'nasil',
        'kim',
        'kac',
        'farz',
        'sunnet',
        'bozar',
        'fazilet',
        'anlam',
        'dua',
        'hukm',
        'caiz',
        'haram',
        'helal',
      ];
      for (final qm in questionMarkers) {
        if (words.contains(qm) || cleanQuery.contains(' $qm')) {
          return false;
        }
      }
      return true;
    }
    return false;
  }

  ChatMessage? _checkShortGreeting(String text) {
    if (text.length > 28) return null;

    const religiousMarkers = [
      'namaz',
      'oruc',
      'abdest',
      'gusul',
      'teyemmum',
      'dua',
      'sure',
      'ayet',
      'hadis',
      'zekat',
      'kaza',
      'kible',
      'haram',
      'helal',
      'caiz',
      'gunah',
      'nedir',
      'nasil',
      'kac',
      'ne zaman',
      'bozar',
    ];
    for (final marker in religiousMarkers) {
      if (text.contains(marker)) return null;
    }

    if (text == 'selam' ||
        text == 'selamun aleykum' ||
        text == 'esselamu aleykum' ||
        text == 'sa' ||
        text == 'slm') {
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: '🌿 **Ve aleyküm selâm ve rahmetullâhi ve berekâtüh!**\n\n'
            'Ezanım İslami Rehber Yapay Zeka Asistanına hoş geldiniz.\n\n'
            'Namaz, oruç, fıkıh, Kur\'an mealleri, dualar veya Ezanım uygulamasındaki özellikler hakkında dilediğiniz soruyu doğrudan sorabilirsiniz.',
        isUser: false,
        timestamp: DateTime.now(),
      );
    }

    if (text == 'merhaba' ||
        text == 'gunaydin' ||
        text == 'iyi gunler' ||
        text == 'hayirli gunler' ||
        text == 'hayirli sabahlar' ||
        text == 'hayirli aksamlar') {
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: '🌙 **Hayırlı ve bereketli günler dilerim!**\n\n'
            'Ben Ezanım uygulamasının İslami Rehber Yapay Zekasıyım. Aklınızdaki dini, fıkhi veya Kur\'an ile ilgili soruyu doğrudan yazabilirsiniz.',
        isUser: false,
        timestamp: DateTime.now(),
      );
    }

    if (text == 'nasilsin' || text == 'ne haber' || text == 'naber') {
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: '🤲 **Elhamdülillâh, çok iyiyim.**\n\n'
            'Size İslami konularda ve ibadetlerinizde rehberlik etmek için hazırım. Sorunuzu sorabilirsiniz.',
        isUser: false,
        timestamp: DateTime.now(),
      );
    }

    if (text.contains('kimsin') ||
        text.contains('sen nesin') ||
        text.contains('ne ise yararsin')) {
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: '✨ **Ezanım İslami Rehber Asistanı:**\n\n'
            'Ben, Ezanım mobil uygulaması için geliştirilmiş dahili İslami danışmanınızım.\n\n'
            '• Fıkıh, namaz, oruç, abdest, zekat, kurban ve günlük ibadet sorularını doğrudan yanıtlama\n'
            '• Kur\'an-ı Kerim sure ve ayet meallerini Diyanet mealinden getirme\n'
            '• Kıble bulucu, Zikirmatik, İmsakiye ve Kaza Takibi gibi modüllere tek dokunuşla yönlendirme\n\n'
            'konularında 7/24 hizmetinizdeyim.',
        isUser: false,
        timestamp: DateTime.now(),
      );
    }

    if (text.contains('tesekkur') ||
        text.contains('sag ol') ||
        text.contains('sagol') ||
        text.contains('allah razi olsun') ||
        text == 'eyvallah') {
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: '🤲 **Cümlemizden Allah razı olsun!**\n\n'
            'Faydalı olabildiysem ne mutlu. Rabbim ibadetlerinizi ve dualarınızı kabul eylesin. Başka bir sorunuz olursa her zaman buradayım.',
        isUser: false,
        timestamp: DateTime.now(),
      );
    }

    return null;
  }

  static const Set<String> _exactIslamicOrAppWords = {
    'hz',
    'din',
    'dini',
    'dinde',
    'rab',
    'rabbim',
    'allah',
    'hac',
    'umre',
    'dua',
    'dualar',
    'duasi',
    'sure',
    'suresi',
    'ayet',
    'ayeti',
    'ezan',
    'ezani',
    'oruc',
    'orucu',
    'zekat',
    'kabe',
    'cami',
    'camii',
    'mescit',
    'kaza',
    'iman',
    'ilim',
    'farz',
    'farzi',
    'cuma',
    'kadir',
    'berat',
    'mirac',
    'mevlid',
    'regaip',
    'vitir',
    'kunut',
    'sehiv',
    'gusul',
    'abdest',
    'nikah',
    'talak',
    'mehir',
    'iddet',
    'sadaka',
    'fitre',
    'fidye',
    'kurban',
    'ihram',
    'tavaf',
    'kible',
    'zikir',
    'tesbih',
    'tespih',
    'meal',
    'meali',
    'tefsir',
    'hadis',
    'siyer',
    'fikih',
    'fikhi',
    'fetva',
    'caiz',
    'haram',
    'helal',
    'gunah',
    'sevap',
    'vacip',
    'sunnet',
    'mekruh',
    'mubah',
    'bidat',
    'sirk',
    'kufur',
    'tovbe',
    'tevbe',
    'kader',
    'ahiret',
    'cennet',
    'cehennem',
    'sirat',
    'mizan',
    'kabir',
    'melek',
    'seytan',
    'cin',
    'nazar',
    'buyu',
    'muska',
    'faiz',
    'riba',
    'kefaret',
    'adak',
    'akika',
    'itikaf',
    'seferi',
    'mesbuk',
    'teravih',
    'teheccud',
    'duha',
    'evvabin',
    'kusluk',
    'rekat',
    'ruku',
    'secde',
    'kiyam',
    'kade',
    'tekbir',
    'kamet',
    'hutbe',
    'vaaz',
    'imam',
    'muezzin',
    'halife',
    'sahabe',
    'ensar',
    'muhacir',
    'bedir',
    'uhud',
    'hendek',
    'hicret',
    'mekke',
    'medine',
    'kudus',
    'kuran',
    'mushaf',
    'cuz',
    'hatim',
    'tilavet',
    'esma',
    'peygamber',
    'resul',
    'nebi',
    'muhammed',
    'ebubekir',
    'omer',
    'osman',
    'ali',
    'hamza',
    'ayse',
    'fatima',
    'hatice',
    'gazali',
    'hanefi',
    'safii',
    'maliki',
    'hanbeli',
    'maturidi',
    'esari',
    'mezhep',
    'musluman',
    'islam',
    'ezanim',
    'vakit',
    'vakitler',
    'vakti',
    'imsak',
    'sahur',
    'iftar',
    'ramazan',
    'bayram',
    'sevval',
    'asure',
    'muharrem',
    'receb',
    'saban',
    'zilhicce',
    'hicri',
    'pusula',
    'seccade',
    'tesettur',
    'basortu',
    'avret',
    'helallik',
    'giybet',
    'iftira',
    'teyemmum',
    'mest',
    'mesh',
    'cenaze',
    'istihare',
    'tadil',
    'erkan',
    'subhaneke',
    'ettehiyyatu',
    'tahiyyat',
    'rabbena',
    'salli',
    'barik',
    'amenerrasulu',
    'istigfar',
    'tevekkul',
    'amentu',
    'sehadet',
    'hayiz',
    'nifas',
    'cunup',
    'ayetel',
    'kursi',
    'ihlas',
    'fatiha',
    'bakara',
    'yasin',
    'felak',
    'nas',
    'kevser',
    'tebbet',
    'maun',
    'kafirun',
    'ibadet',
    'rozet',
    'basari',
    'ayar',
    'ayarlar',
    'sukur',
    'sukru',
    'sukrun',
    'sabir',
    'sabri',
    'takva',
    'bereket',
    'rahmet',
    'magfiret',
    'fazilet',
    'fazileti',
  };

  static const List<String> _stemIslamicOrAppSignals = [
    'namaz',
    'abdest',
    'oruc',
    'zekat',
    'kurban',
    'kuran',
    'peygamber',
    'islam',
    'musluman',
    'ayet',
    'sure',
    'hadis',
    'fikih',
    'fetva',
    'gunah',
    'sevap',
    'sunnet',
    'mekruh',
    'zikir',
    'tesbih',
    'tespih',
    'kible',
    'imsak',
    'iftar',
    'sahur',
    'ramazan',
    'kandil',
    'tesettur',
    'tovbe',
    'tevbe',
    'istigfar',
    'teyemmum',
    'istihare',
    'teravih',
    'teheccud',
    'cenaze',
    'seferi',
    'kefaret',
    'ahiret',
    'cehennem',
    'cennet',
    'mezhep',
    'sahabe',
    'siyer',
    'tefsir',
    'ibadet',
    'ezanim',
    'zikirmatik',
    'imsakiye',
    'esmaul',
    'cebrail',
    'mikail',
    'israfil',
    'azrail',
    'kul hakki',
    'anne baba',
    'sila i rahim',
    'burun spreyi',
    'goz damlasi',
    'kulak damlasi',
    'astim spreyi',
    'yara bandi',
    'ezan',
    'vakit',
    'sukr',
    'sukur',
    'sabir',
    'sabr',
    'takva',
    'tevekkul',
    'fazilet',
  ];

  bool _hasIslamicOrAppIntent(
    String rawQuery,
    String cleanQuery,
    List<ChatMessage> recentHistory,
  ) {
    final words =
        cleanQuery.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

    for (final w in words) {
      if (_exactIslamicOrAppWords.contains(w)) {
        return true;
      }
    }

    for (final stem in _stemIslamicOrAppSignals) {
      if (cleanQuery.contains(stem)) {
        return true;
      }
    }

    const nonIslamicTimeWords = {
      'yarin',
      'bugun',
      'hafta',
      'aylar',
      'yil',
      'okul',
      'hava',
    };
    for (final w in words) {
      if (nonIslamicTimeWords.contains(w)) continue;
      if (w.length >= 4 || _consonantSkeleton(w).length >= 3) {
        for (final target in _exactIslamicOrAppWords) {
          if (target.length >= 4 && _fuzzyTokenMatches(w, target)) {
            return true;
          }
        }
        for (final stem in _stemIslamicOrAppSignals) {
          if (!stem.contains(' ') &&
              stem.length >= 4 &&
              _fuzzyTokenMatches(w, stem)) {
            return true;
          }
        }
      }
    }

    if (QuranAiLookup.containsSurahReference(rawQuery)) {
      return true;
    }

    // Allow short religious follow-ups right after an active religious answer
    if (words.length <= 4 && recentHistory.isNotEmpty) {
      final hasPreviousReligiousReply =
          recentHistory.any((m) => !m.isUser && !m.isNotice);
      if (hasPreviousReligiousReply) {
        const followUpCues = [
          'peki',
          'nasil',
          'sartlari',
          'farzi',
          'kac',
          'neden',
          'devam',
          'acikla',
          'ornek',
          'hanefi',
          'safii',
          'kefaret',
          'kaza',
        ];
        if (words.any((w) => followUpCues.contains(w))) {
          return true;
        }
      }
    }

    return false;
  }

  bool _isNonReligious(String text) {
    const religiousOverride = [
      'haram',
      'helal',
      'caiz',
      'gunah',
      'sevap',
      'dinde',
      'islam',
      'fikih',
      'hukmu',
      'oruc',
      'abdest',
      'namaz',
      'zekat',
      'sadaka',
      'dua',
      'kuran',
      'hadis',
    ];
    for (final bad in IslamicKnowledgeBase.nonReligiousKeywords) {
      if (text.contains(_normalize(bad))) {
        final hasReligiousContext =
            religiousOverride.any((kw) => text.contains(kw));
        if (!hasReligiousContext) {
          return true;
        }
      }
    }
    return false;
  }

  Future<String?> _tryFetvaNet(String rawQuery) async {
    try {
      final tokens = _meaningfulTokens(_normalize(rawQuery));
      final searchTerms =
          tokens.isNotEmpty ? tokens.take(4).join(' ') : rawQuery.trim();
      final url = Uri.parse(
        'https://www.fetva.net/wp-json/wp/v2/posts?search=${Uri.encodeComponent(searchTerms)}&per_page=8&_fields=title,content',
      );
      final response = await http
          .get(url, headers: {'User-Agent': 'EzanimAndroid/1.0'})
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;

      final list = jsonDecode(utf8.decode(response.bodyBytes));
      if (list is! List || list.isEmpty) return null;

      for (final item in list) {
        if (item is! Map<String, dynamic>) continue;
        final rawTitle = item['title']?['rendered'] as String? ?? '';
        final rawBody = item['content']?['rendered'] as String? ?? '';
        final title = _stripAndDecodeHtml(rawTitle);
        final body = _stripAndDecodeHtml(rawBody);
        if (body.length <= 80) continue;

        final normCombined = _normalize('$title $body');
        final hasOverlap = tokens.isEmpty ||
            tokens.any((t) => normCombined.contains(t));
        if (!hasOverlap) continue;

        final summary = _truncateAtSentence(body, 900);
        return '📚 **$title**\n\n$summary';
      }
    } catch (e) {
      debugPrint('Fetva.net lookup error: $e');
    }
    return null;
  }

  Future<String?> _tryTurkishWikipedia(String rawQuery) async {
    try {
      final tokens = _meaningfulTokens(_normalize(rawQuery));
      final baseTerms =
          tokens.isNotEmpty ? tokens.take(4).join(' ') : rawQuery.trim();
      final normBase = _normalize(baseTerms);
      final hasIslamicTerm = normBase.contains('islam') ||
          normBase.contains('peygamber') ||
          normBase.contains('namaz') ||
          normBase.contains('oruc') ||
          normBase.contains('kuran') ||
          normBase.contains('sahabe') ||
          normBase.contains('mezhep') ||
          normBase.contains('halife');
      final searchTerms = hasIslamicTerm ? baseTerms : '$baseTerms İslam';

      final url = Uri.parse(
        'https://tr.wikipedia.org/w/api.php?action=query&generator=search&gsrsearch=${Uri.encodeComponent(searchTerms)}&gsrlimit=3&prop=extracts&exintro=1&explaintext=1&format=json&utf8=1',
      );
      final response = await http
          .get(
            url,
            headers: {
              'User-Agent': 'EzanimAndroid/1.0 (https://ezanim.app)',
            },
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;

      final data =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final pages = data['query']?['pages'] as Map<String, dynamic>?;
      if (pages == null || pages.isEmpty) return null;

      final pageList = pages.values.whereType<Map<String, dynamic>>().toList()
        ..sort((a, b) =>
            ((a['index'] as int?) ?? 99).compareTo((b['index'] as int?) ?? 99));

      const disqualifiers = [
        'dizi oyuncusu',
        'sinema oyuncusu',
        'futbolcu',
        'basketbolcu',
        'sarkici',
        'albumu',
        'yarismasi',
        'video oyunu',
        'televizyon dizisi',
      ];
      const domainTerms = [
        'islam',
        'musluman',
        'kuran',
        'peygamber',
        'sahabe',
        'hadis',
        'fikih',
        'mezhep',
        'namaz',
        'oruc',
        'zekat',
        'hac',
        'umre',
        'abdest',
        'gusul',
        'teyemmum',
        'cami',
        'mescid',
        'kabe',
        'mekke',
        'medine',
        'allah',
        'sure',
        'ayet',
        'sunnet',
        'farz',
        'vacip',
        'helal',
        'haram',
        'caiz',
        'kible',
        'kandil',
        'ramazan',
        'halife',
        'imam',
        'tasavvuf',
        'tefsir',
        'siyer',
        'gazve',
        'hicret',
        'sehit',
        'melek',
        'ahiret',
        'kiyamet',
        'dua',
        'zikir',
        'kurban',
        'sadaka',
        'fetva',
      ];

      for (final page in pageList) {
        final title = (page['title'] as String? ?? '').trim();
        final extract = (page['extract'] as String? ?? '')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        if (extract.length < 60) continue;

        final normCombined = _normalize('$title $extract');
        if (disqualifiers.any((d) => normCombined.contains(d))) {
          continue;
        }

        final matchedDomainTerms =
            domainTerms.where((dt) => normCombined.contains(dt)).length;
        if (matchedDomainTerms < 2) {
          continue;
        }

        final hasOverlap = tokens.isEmpty ||
            tokens.any((t) => normCombined.contains(t));
        if (!hasOverlap) continue;

        final summary = _truncateAtSentence(extract, 900);
        return '📖 **$title**\n\n$summary';
      }
    } catch (e) {
      debugPrint('Turkish Wikipedia lookup error: $e');
    }
    return null;
  }

  Future<String?> _tryGroq(
    String prompt,
    List<ChatMessage> recentHistory,
  ) async {
    final apiKey = AiConstants.groqApiKey.trim();
    if (apiKey.isEmpty) return null;
    final messages = <Map<String, String>>[
      {'role': 'system', 'content': systemInstruction},
      for (final msg in recentHistory)
        {'role': msg.isUser ? 'user' : 'assistant', 'content': msg.text},
      {'role': 'user', 'content': prompt},
    ];

    for (final model in AiConstants.groqModels) {
      try {
        final response = await http
            .post(
              Uri.parse(AiConstants.groqEndpoint),
              headers: {
                'Content-Type': 'application/json; charset=utf-8',
                'Authorization': 'Bearer $apiKey',
              },
              body: jsonEncode({
                'model': model,
                'messages': messages,
                'temperature': 0.35,
                'max_tokens': 1024,
              }),
            )
            .timeout(const Duration(seconds: 12));
        if (response.statusCode == 200) {
          final data =
              jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
          final choices = data['choices'] as List?;
          if (choices != null && choices.isNotEmpty) {
            final text = choices[0]['message']?['content'] as String?;
            if (text != null && text.trim().isNotEmpty) return text.trim();
          }
        }
      } catch (e) {
        debugPrint('Optional Groq error ($model): $e');
      }
    }
    return null;
  }

  Future<String?> _tryCloudGemini(
    String prompt,
    List<ChatMessage> recentHistory,
  ) async {
    final apiKey = AiConstants.geminiApiKey.trim();
    if (apiKey.isEmpty) return null;

    final contents = <Map<String, dynamic>>[
      for (final msg in recentHistory)
        {
          'role': msg.isUser ? 'user' : 'model',
          'parts': [
            {'text': msg.text}
          ],
        },
      {
        'role': 'user',
        'parts': [
          {'text': prompt}
        ],
      },
    ];

    for (final model in AiConstants.geminiModels) {
      try {
        final url = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
        );
        final response = await http
            .post(
              url,
              headers: {'Content-Type': 'application/json; charset=utf-8'},
              body: jsonEncode({
                'systemInstruction': {
                  'parts': [
                    {'text': systemInstruction}
                  ]
                },
                'contents': contents,
                'generationConfig': {
                  'temperature': 0.35,
                  'maxOutputTokens': 1024,
                },
              }),
            )
            .timeout(const Duration(seconds: 12));
        if (response.statusCode == 200) {
          final data =
              jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
          final candidates = data['candidates'] as List?;
          if (candidates != null && candidates.isNotEmpty) {
            final parts = candidates[0]['content']?['parts'] as List?;
            if (parts != null && parts.isNotEmpty) {
              final text = parts[0]['text'] as String?;
              if (text != null && text.trim().isNotEmpty) return text.trim();
            }
          }
        }
      } catch (e) {
        debugPrint('Optional Gemini error ($model): $e');
      }
    }
    return null;
  }

  String _gracefulFallback(IslamicTopicResponse? matchedFeature) {
    if (matchedFeature != null) {
      return matchedFeature.answer;
    }
    return '🌙 **İslami Rehberlik:**\n\n'
        'Sorunuzu daha net anlayabilmem için konuyu biraz daha açık veya farklı anahtar kelimelerle yazabilirsiniz.\n\n'
        '• **Fıkıh & İbadet:** *"Abdesti bozanlar"*, *"Oruçluyken burun spreyi"*, *"Sabah namazının sünneti"*, *"İstihare namazı"*, *"Kripto para caiz mi"*,\n'
        '• **Kur\'an-ı Kerim Mealleri:** *"İhlas suresi meali"*, *"Bakara 255"*, *"Kur\'an\'da sabır ayetleri"*,\n'
        '• **Uygulama Modülleri:** *"Zikirmatik nerede?"*, *"Kıble bulucu nerede?"*, *"Kaza takibi nerede?"*\n\n'
        'şeklinde dilediğiniz soruyu sorabilirsiniz.';
  }

  static String _stripAndDecodeHtml(String html) {
    var text = html
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p\s*>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<[^>]+>'), ' ');

    const namedEntities = {
      '&nbsp;': ' ',
      '&amp;': '&',
      '&quot;': '"',
      '&apos;': "'",
      '&lsquo;': "'",
      '&rsquo;': "'",
      '&ldquo;': '"',
      '&rdquo;': '"',
      '&ndash;': '–',
      '&mdash;': '—',
      '&hellip;': '...',
      '&uuml;': 'ü',
      '&Uuml;': 'Ü',
      '&ouml;': 'ö',
      '&Ouml;': 'Ö',
      '&ccedil;': 'ç',
      '&Ccedil;': 'Ç',
    };
    namedEntities.forEach((entity, char) {
      text = text.replaceAll(entity, char);
    });

    text = text.replaceAllMapped(RegExp(r'&#(\d+);'), (m) {
      final code = int.tryParse(m.group(1)!);
      return code != null ? String.fromCharCode(code) : '';
    });
    text = text.replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);'), (m) {
      final code = int.tryParse(m.group(1)!, radix: 16);
      return code != null ? String.fromCharCode(code) : '';
    });

    return text
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  static String _truncateAtSentence(String text, int maxChars) {
    if (text.length <= maxChars) return text;
    final sub = text.substring(0, maxChars);
    final lastDot = sub.lastIndexOf('.');
    if (lastDot > maxChars ~/ 2) {
      return sub.substring(0, lastDot + 1).trim();
    }
    final lastSpace = sub.lastIndexOf(' ');
    if (lastSpace > 0) {
      return '${sub.substring(0, lastSpace).trim()}...';
    }
    return '${sub.trim()}...';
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
