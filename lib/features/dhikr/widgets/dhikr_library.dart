import '../../../features/tools/models/dhikr_model.dart';

/// Önceden tanımlı otantik zikir listesi.
class DhikrLibrary {
  static List<DhikrModel> get presets => [
        DhikrModel(
          id: 'subhanallah',
          title: 'Sübhanallah',
          arabicText: 'سُبْحَانَ اللَّهِ',
          meaning: 'Allah her türlü noksanlıktan münezzehtir.',
          targetCount: 33,
          currentCount: 0,
          lapCount: 0,
        ),
        DhikrModel(
          id: 'elhamdulillah',
          title: 'Elhamdülillah',
          arabicText: 'الْحَمْدُ لِلَّهِ',
          meaning: 'Hamd, şükür yalnızca Allah\'a aittir.',
          targetCount: 33,
          currentCount: 0,
          lapCount: 0,
        ),
        DhikrModel(
          id: 'allahuekber',
          title: 'Allahu Ekber',
          arabicText: 'اللَّهُ أَكْبَرُ',
          meaning: 'Allah en büyüktür.',
          targetCount: 33,
          currentCount: 0,
          lapCount: 0,
        ),
        DhikrModel(
          id: 'lailahe',
          title: 'Lâ ilâhe illallah',
          arabicText: 'لَا إِلَهَ إِلَّا اللَّهُ',
          meaning: 'Allah\'tan başka ilah yoktur.',
          targetCount: 100,
          currentCount: 0,
          lapCount: 0,
        ),
        DhikrModel(
          id: 'salavat',
          title: 'Salavat-ı Şerife',
          arabicText: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
          meaning: 'Allah\'ım, Muhammed\'e salat eyle.',
          targetCount: 100,
          currentCount: 0,
          lapCount: 0,
        ),
        DhikrModel(
          id: 'estağfirullah',
          title: 'Estağfirullah',
          arabicText: 'أَسْتَغْفِرُ اللَّهَ',
          meaning: 'Allah\'tan bağışlanma dilerim.',
          targetCount: 33,
          currentCount: 0,
          lapCount: 0,
        ),
        DhikrModel(
          id: 'havkale',
          title: 'Havkale',
          arabicText: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
          meaning: 'Güç ve kuvvet yalnız Allah\'a aittir.',
          targetCount: 33,
          currentCount: 0,
          lapCount: 0,
        ),
      ];
}
