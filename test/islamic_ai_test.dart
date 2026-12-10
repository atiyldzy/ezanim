import 'package:flutter_test/flutter_test.dart';
import 'package:ezanim/features/islamic_ai/services/islamic_ai_service.dart';

void main() {
  late IslamicAiService service;

  setUp(() {
    service = IslamicAiService();
  });

  group('Islamic AI Service Tests', () {
    test('Navigates to Zikirmatik when asked where dhikr counter is', () async {
      final res = await service.answerQuestion('uygulamada zikirmatik nerede?');
      expect(res.actionType, equals('dhikr'));
      expect(res.actionTitle, contains('Zikirmatiğe'));
      expect(res.isNotice, isFalse);
    });

    test('Navigates to Quran when asked about Quran', () async {
      final res = await service.answerQuestion('kuranı kerim nerede sure okumak istiyorum');
      expect(res.actionType, equals('quran'));
      expect(res.actionTitle, contains('Kur\'an'));
    });

    test('Navigates to Qibla when asked about Qibla compass', () async {
      final res = await service.answerQuestion('kıble bulucu pusula nerede?');
      expect(res.actionType, equals('qibla'));
      expect(res.actionTitle, contains('Kıble'));
    });

    test('Answers pure religious questions (Abdestin farzları)', () async {
      final res = await service.answerQuestion('abdestin farzları nelerdir?');
      expect(res.text, contains('Maide'));
      expect(res.text, contains('Yüzü yıkamak'));
      expect(res.isNotice, isFalse);
    });

    test('Answers pure religious questions (Sehiv secdesi)', () async {
      final res = await service.answerQuestion('sehiv secdesi nasıl yapılır?');
      expect(res.text, contains('Ettehiyyâtü'));
      expect(res.isNotice, isFalse);
    });

    test('Strictly rejects non-religious worldly questions (football)', () async {
      final res = await service.answerQuestion('galatasaray maçı kaç kaç bitti?');
      expect(res.isNotice, isTrue);
      expect(res.text, contains('Ben sadece **İslamiyet**'));
    });

    test('Strictly rejects non-religious worldly questions (cooking)', () async {
      final res = await service.answerQuestion('bana bir pasta tarifi ver');
      expect(res.isNotice, isTrue);
      expect(res.text, contains('Dini olmayan'));
    });

    test('Strictly rejects non-religious worldly questions (programming)', () async {
      final res = await service.answerQuestion('bana python kodu yaz');
      expect(res.isNotice, isTrue);
      expect(res.text, contains('Dini olmayan'));
    });
  });
}
