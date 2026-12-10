import 'package:hive_flutter/hive_flutter.dart';
import '../models/location/coordinates_model.dart';
import '../models/location/location_model.dart';
import '../models/location/prayer_time_model.dart';
import '../../features/quran/models/surah_model.dart';
import '../../features/quran/models/ayah_model.dart';
import '../../features/quran/models/reciter_model.dart';
import '../../features/tools/models/dhikr_model.dart';
import '../../features/tools/models/kaza_model.dart';
import '../../features/tools/models/esma_model.dart';
import '../../features/habit_tracker/models/habit_model.dart';

class HiveRegister {
  static Future<void> init() async {
    await Hive.initFlutter();

    void safeRegister<T>(TypeAdapter<T> adapter) {
      if (!Hive.isAdapterRegistered(adapter.typeId)) {
        Hive.registerAdapter(adapter);
      }
    }

    // Register Adapters safely
    safeRegister(CoordinatesModelAdapter());
    safeRegister(LocationModelAdapter());
    safeRegister(PrayerTimeModelAdapter());
    safeRegister(SurahModelAdapter());
    safeRegister(AyahModelAdapter());
    safeRegister(ReciterModelAdapter());
    safeRegister(DhikrModelAdapter());
    safeRegister(KazaModelAdapter());
    safeRegister(EsmaModelAdapter());
    safeRegister(HabitModelAdapter());

    // Open Boxes safely
    if (!Hive.isBoxOpen('settingsBox')) await Hive.openBox('settingsBox');
    if (!Hive.isBoxOpen('prayerTimesBox')) await Hive.openBox('prayerTimesBox');
    if (!Hive.isBoxOpen('quranProgressBox')) await Hive.openBox('quranProgressBox');
    if (!Hive.isBoxOpen('dhikrBox')) await Hive.openBox('dhikrBox');
    if (!Hive.isBoxOpen('kazaBox')) await Hive.openBox('kazaBox');
    if (!Hive.isBoxOpen('religiousDaysBox')) await Hive.openBox('religiousDaysBox');
    if (!Hive.isBoxOpen('habitBox')) await Hive.openBox<HabitModel>('habitBox');
  }
}
