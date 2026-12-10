import 'package:flutter_test/flutter_test.dart';
import 'package:ezanim/core/models/location/coordinates_model.dart';
import 'package:ezanim/core/models/location/prayer_time_model.dart';
import 'package:ezanim/features/islamic_ai/models/chat_message.dart';
import 'package:ezanim/features/islamic_ai/services/islamic_ai_service.dart';

void main() {
  final service = IslamicAiService();

  final mersinToday = PrayerTimeModel(
    imsak: DateTime(2026, 12, 1, 6, 12),
    fajr: DateTime(2026, 12, 1, 6, 12),
    sunrise: DateTime(2026, 12, 1, 7, 42),
    dhuhr: DateTime(2026, 12, 1, 12, 38),
    asr: DateTime(2026, 12, 1, 15, 7),
    maghrib: DateTime(2026, 12, 1, 17, 25),
    isha: DateTime(2026, 12, 1, 18, 48),
    date: DateTime(2026, 12, 1),
    calculationMethod: 'Diyanet',
  );

  final mersinTomorrow = PrayerTimeModel(
    imsak: DateTime(2026, 12, 2, 6, 13),
    fajr: DateTime(2026, 12, 2, 6, 13),
    sunrise: DateTime(2026, 12, 2, 7, 43),
    dhuhr: DateTime(2026, 12, 2, 12, 39),
    asr: DateTime(2026, 12, 2, 15, 8),
    maghrib: DateTime(2026, 12, 2, 17, 26),
    isha: DateTime(2026, 12, 2, 18, 49),
    date: DateTime(2026, 12, 2),
    calculationMethod: 'Diyanet',
  );

  final samplePrayerContext = LivePrayerContext(
    todayTimes: mersinToday,
    monthlyTimes: [mersinToday, mersinTomorrow],
    coordinates: CoordinatesModel(latitude: 36.8, longitude: 34.6333),
    city: 'Mersin',
    district: 'Toroslar',
    nextPrayerSlot: 'maghrib',
    countdown: '01:05:12',
    hijriDate: '21 Cemaziyelahir 1448',
    nowOverride: DateTime(2026, 12, 1, 16, 20),
  );

  test('Pure navigation query returns dhikr action immediately', () async {
    final res = await service.answerQuestion('Zikirmatik nerede?');
    expect(res.isUser, isFalse);
    expect(res.actionType, 'dhikr');
    expect(res.actionTitle, isNotNull);
  });

  test('Tomorrow, day-after, and city-specific prayer times work using real location', () async {
    final tomorrow = await service.answerQuestion(
      'yarn in ezan saatleri',
      prayerContext: samplePrayerContext,
    );
    expect(tomorrow.isNotice, isFalse);
    expect(tomorrow.text.contains('Mersin (Toroslar)'), isTrue);
    expect(tomorrow.text.contains('Yarınki Ezan Saatleri (02.12.2026)'), isTrue);
    expect(tomorrow.text.contains('06:13'), isTrue);
    expect(tomorrow.text.contains('17:26'), isTrue);
    expect(tomorrow.text.contains('06:12'), isFalse);
    expect(tomorrow.text.contains('Sıradaki Vakit'), isFalse);

    final tomorrowAksam = await service.answerQuestion(
      'yarn in akşam ezanı kaçta',
      prayerContext: samplePrayerContext,
    );
    expect(tomorrowAksam.text.contains('Akşam (İftar) Vakti'), isTrue);
    expect(tomorrowAksam.text.contains('17:26'), isTrue);

    final dayAfter = await service.answerQuestion(
      'öbür gün ezan saatleri',
      prayerContext: samplePrayerContext,
    );
    expect(dayAfter.text.contains('Mersin (Toroslar)'), isTrue);
    expect(dayAfter.text.contains('Öbür Günkü Ezan Saatleri (03.12.2026)'), isTrue);

    final ankaraTomorrow = await service.answerQuestion(
      'Ankara yarın ezan saatleri',
      prayerContext: samplePrayerContext,
    );
    expect(ankaraTomorrow.text.contains('Ankara İçin Yarınki Ezan Saatleri (02.12.2026)'), isTrue);
    expect(ankaraTomorrow.text.contains('Mersin'), isFalse);
  });

  test('Live prayer times work accurately even right after "nasl klnr namaz"', () async {
    final historyAfterPrayerHowTo = [
      ChatMessage(
        id: 'u1',
        text: 'nasl klnr namaz',
        isUser: true,
        timestamp: DateTime.now(),
      ),
      ChatMessage(
        id: 'a1',
        text: 'Namaz Nasıl Kılınır? (Adım Adım Uygulamalı Rehber)',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    ];

    final schedule = await service.answerQuestion(
      'ezan saatlri',
      history: historyAfterPrayerHowTo,
      prayerContext: samplePrayerContext,
    );
    expect(schedule.isUser, isFalse);
    expect(schedule.isNotice, isFalse);
    expect(schedule.text.contains('Namaz Nasıl Kılınır?'), isFalse);
    expect(schedule.text.contains('Mersin (Toroslar)'), isTrue);
    expect(schedule.text.contains('06:12'), isTrue);
    expect(schedule.text.contains('17:25'), isTrue);
    expect(schedule.actionType, 'home');
  });

  test('Genuine follow-up question preserves context smoothly', () async {
    final history = [
      ChatMessage(
        id: 'u1',
        text: 'Sabah namazının sünnetini cemaate yetişmek için kılamadım ne yapmalıyım?',
        isUser: true,
        timestamp: DateTime.now(),
      ),
      ChatMessage(
        id: 'a1',
        text: 'Hanefi mezhebine göre farza uyulur, güneş doğduktan sonra kaza edilebilir.',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    ];

    final followUp = await service.answerQuestion(
      'peki şafii mezhebinde nasıl?',
      history: history,
    );
    expect(followUp.isNotice, isFalse);
    expect(followUp.text.toLowerCase().contains('şafii'), isTrue);
    expect(followUp.text.toLowerCase().contains('sabah'), isTrue);
  });

  test('Misspelled and how-to queries return step-by-step Islamic guides', () async {
    final prayer = await service.answerQuestion('nasl klnr namaz');
    expect(prayer.isUser, isFalse);
    expect(prayer.isNotice, isFalse);
    final pLower = prayer.text.toLowerCase();
    expect(pLower.contains('iftitah'), isTrue);
    expect(pLower.contains('rükû'), isTrue);
    expect(pLower.contains('secde'), isTrue);
    expect(pLower.contains('selam'), isTrue);
    expect(pLower.contains('rekat'), isTrue);

    final fasting = await service.answerQuestion('oruc nasl tutlr');
    expect(fasting.isNotice, isFalse);
    final fLower = fasting.text.toLowerCase();
    expect(fLower.contains('sahur'), isTrue);
    expect(fLower.contains('niyet'), isTrue);
    expect(fLower.contains('imsak'), isTrue);
    expect(fLower.contains('iftar'), isTrue);

    final wudu = await service.answerQuestion('abdst nasl alnr');
    expect(wudu.isNotice, isFalse);
    expect(wudu.text.toLowerCase().contains('bileklere'), isTrue);
    expect(wudu.text.toLowerCase().contains('meshedilir'), isTrue);

    final ghusl = await service.answerQuestion('gusl nasl alnr');
    expect(ghusl.isNotice, isFalse);
    expect(ghusl.text.toLowerCase().contains('kuru yer kalmayacak'), isTrue);

    final dua = await service.answerQuestion('dua nasl edlr');
    expect(dua.isNotice, isFalse);
    expect(dua.text.toLowerCase().contains('salavat'), isTrue);
    expect(dua.text.toLowerCase().contains('kıbleye'), isTrue);
  });

  test('Specific fiqh questions return direct accurate answers with zero API-key prompts', () async {
    final queries = {
      'Selam, oruçluyken burun spreyi kullanmak orucu bozar mı?': 'burun spreyi',
      'Kripto para almak caiz mi?': 'kripto',
      'İstihare namazı nasıl kılınır?': 'istihare',
      'Sabah namazının sünnetini cemaate yetişmek için kılamadım ne yapmalıyım?': 'hanefi',
    };

    for (final entry in queries.entries) {
      final res = await service.answerQuestion(entry.key);
      expect(res.isUser, isFalse);
      expect(res.isNotice, isFalse);
      expect(res.actionType == 'ai_settings', isFalse);
      expect(res.text.contains('Ücretsiz Bulut AI'), isFalse);
      expect(res.text.contains('API anahtarı'), isFalse);
      expect(res.text.toLowerCase().contains(entry.value), isTrue,
          reason: 'Expected "${entry.value}" in response for "${entry.key}"');
    }
  });

  test('Live Diyanet Quran lookup returns Surah and Ayah meals', () async {
    final ihlas = await service.answerQuestion('İhlas suresi meali');
    expect(ihlas.isUser, isFalse);
    expect(ihlas.text.contains('İhlâs Suresi'), isTrue);
    expect(ihlas.text.toLowerCase().contains('allah'), isTrue);
    expect(ihlas.actionType, 'quran');

    final bakara = await service.answerQuestion('Bakara 255');
    expect(bakara.isUser, isFalse);
    expect(bakara.text.contains('Bakara Suresi, 255. Ayet'), isTrue);
    expect(bakara.text.contains('Diyanet Meali'), isTrue);
  });

  test('Non-religious queries are strictly rejected with religious-only notice', () async {
    const blockedQueries = [
      'saat kac dedim',
      'hava bugün nasıl',
      'Beren Saat kimdir?',
      'bugün ne yemek yapsam',
      'Galatasaray maçı kaçta?',
    ];

    for (final q in blockedQueries) {
      final res = await service.answerQuestion(q);
      expect(res.isNotice, isTrue, reason: 'Expected rejection notice for "$q"');
      expect(res.text.contains('Beren Saat'), isFalse);
      expect(res.text.contains('sadece'), isTrue);
    }

    final allowedRuling = await service.answerQuestion('Kripto para almak caiz mi?');
    expect(allowedRuling.isNotice, isFalse);

    final allowedPrayerTime = await service.answerQuestion(
      'Ezana kaç saat var?',
      prayerContext: samplePrayerContext,
    );
    expect(allowedPrayerTime.isNotice, isFalse);
    expect(allowedPrayerTime.text.contains('17:25'), isTrue);

    for (final blockedFuture in ['yarın okul var mı', 'yarın hava durumu']) {
      final res = await service.answerQuestion(
        blockedFuture,
        prayerContext: samplePrayerContext,
      );
      expect(res.isNotice, isTrue,
          reason: 'Expected religious-only notice for "$blockedFuture"');
    }
  });

  test('Short date, slot, and city follow-ups like "yarin icin" work accurately', () async {
    final standaloneBare = await service.answerQuestion(
      'yarin icin',
      prayerContext: samplePrayerContext,
    );
    expect(standaloneBare.isNotice, isFalse);
    expect(standaloneBare.text.contains('Mersin (Toroslar)'), isTrue);
    expect(standaloneBare.text.contains('Yarınki Ezan Saatleri (02.12.2026)'), isTrue);
    expect(standaloneBare.text.contains('06:13'), isTrue);
    expect(standaloneBare.text.contains('17:26'), isTrue);

    final standaloneTurkish = await service.answerQuestion(
      'yarın için',
      prayerContext: samplePrayerContext,
    );
    expect(standaloneTurkish.text.contains('Yarınki Ezan Saatleri (02.12.2026)'), isTrue);

    final historyAllTimes = [
      ChatMessage(
        id: 'u1',
        text: 'ezan saatlri',
        isUser: true,
        timestamp: DateTime.now(),
      ),
      ChatMessage(
        id: 'a1',
        text: 'Mersin (Toroslar) İçin Bugünkü Ezan Saatleri (01.12.2026)\n• İmsak: 06:12',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    ];
    final followUpTomorrow = await service.answerQuestion(
      'yarin icin',
      history: historyAllTimes,
      prayerContext: samplePrayerContext,
    );
    expect(followUpTomorrow.text.contains('Mersin (Toroslar)'), isTrue);
    expect(followUpTomorrow.text.contains('Yarınki Ezan Saatleri (02.12.2026)'), isTrue);
    expect(followUpTomorrow.text.contains('17:26'), isTrue);

    final followUpDayAfter = await service.answerQuestion(
      'peki öbür gün',
      history: historyAllTimes,
      prayerContext: samplePrayerContext,
    );
    expect(followUpDayAfter.text.contains('Öbür Günkü Ezan Saatleri (03.12.2026)'), isTrue);

    final followUpCity = await service.answerQuestion(
      'peki Ankara için',
      history: historyAllTimes,
      prayerContext: samplePrayerContext,
    );
    expect(followUpCity.text.contains('Ankara İçin Bugünkü Ezan Saatleri'), isTrue);

    final historyAksamSlot = [
      ChatMessage(
        id: 'u1',
        text: 'akşam ezanı kaçta',
        isUser: true,
        timestamp: DateTime.now(),
      ),
      ChatMessage(
        id: 'a1',
        text: 'Mersin (Toroslar) İçin Bugünkü Ezan Saatleri (01.12.2026)\nAkşam (İftar) Vakti: 17:25',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    ];
    final followUpTomorrowAksam = await service.answerQuestion(
      'yarin icin',
      history: historyAksamSlot,
      prayerContext: samplePrayerContext,
    );
    expect(followUpTomorrowAksam.text.contains('Akşam (İftar) Vakti:** **17:26'), isTrue);
  });

  test('Turkish uppercase/special characters (İ, I, Ğ, Ü, Ş, Ö, Ç) normalize cleanly', () async {
    final ihlasUpper = await service.answerQuestion('İHLAS SURESİ MEALİ');
    expect(ihlasUpper.isNotice, isFalse);
    expect(ihlasUpper.text.contains('İhlâs Suresi'), isTrue);

    final imsakUpper = await service.answerQuestion(
      'İMSAK SAAT KAÇTA',
      prayerContext: samplePrayerContext,
    );
    expect(imsakUpper.isNotice, isFalse);
    expect(imsakUpper.text.contains('İmsak (Sahur / Sabah) Vakti:** **06:12'), isTrue);

    final ikindiUpper = await service.answerQuestion(
      'YARIN İKİNDİ KAÇTA',
      prayerContext: samplePrayerContext,
    );
    expect(ikindiUpper.isNotice, isFalse);
    expect(ikindiUpper.text.contains('İkindi Vakti:** **15:08'), isTrue);

    final igdirUpper = await service.answerQuestion(
      'IĞDIR YARIN EZAN SAATLERİ',
      prayerContext: samplePrayerContext,
    );
    expect(igdirUpper.isNotice, isFalse);
    expect(igdirUpper.text.contains('Iğdır İçin Yarınki Ezan Saatleri (02.12.2026)'), isTrue);

    final istihareUpper = await service.answerQuestion('İSTİHARE NAMAZI NASIL KILINIR');
    expect(istihareUpper.isNotice, isFalse);
    expect(istihareUpper.text.toLowerCase().contains('istihare'), isTrue);

    final sukurUpper = await service.answerQuestion('ŞÜKRÜN FAZİLETİ');
    expect(sukurUpper.isNotice, isFalse);
  });

  test('Calendar dates like "ayın 10\'u", "ayın onu için", "Ayn 10", "10 Aralık", "10.12.2026" work', () async {
    const calendarQueries = [
      "ayın 10'u için",
      'ayın onu için',
      'Ayn 10',
      '10 Aralık ezan saatleri',
      '10.12.2026',
    ];

    for (final q in calendarQueries) {
      final res = await service.answerQuestion(
        q,
        prayerContext: samplePrayerContext,
      );
      expect(res.isNotice, isFalse, reason: 'Expected calendar prayer times for "$q"');
      expect(res.text.contains('Mersin (Toroslar)'), isTrue,
          reason: 'Expected Mersin location for "$q"');
      expect(res.text.contains('10.12.2026'), isTrue,
          reason: 'Expected 10.12.2026 in response for "$q", got:\n${res.text}');
    }
  });
}
