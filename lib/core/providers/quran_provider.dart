import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/quran/models/surah_model.dart';
import '../../features/quran/models/ayah_model.dart';
import '../../core/models/quran_data.dart';

class QuranProvider extends ChangeNotifier {
  // Surah list state
  List<Map<String, dynamic>> allSurahsData = [];
  List<Map<String, dynamic>> filteredSurahs = [];

  SurahModel? currentSurah;
  String currentSurahName = '';
  List<AyahModel> currentAyahs = [];
  Set<int> _globalBookmarkedAyahs = {};
  Set<int> bookmarkedSurahs = {};
  int currentAyahIndex = 0;
  
  // Last read tracking
  int lastReadSurah = 1;
  int lastReadAyah = 1;

  // Audio Engine State
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isPlaying = false;
  String selectedReciter = 'ar.alafasy';
  double playbackSpeed = 1.0;

  static const Map<String, String> reciters = {
    'ar.alafasy': 'Mishary Rashid Alafasy',
    'ar.abdulbasitmurattal': 'AbdulBaset AbdulSamad',
    'ar.husary': 'Mahmoud Khalil Al-Husary',
    'ar.abdurrahmaansudais': 'Abdur-Rahman As-Sudais',
    'tr.vakfi-audio': 'Türkçe Sesli Meal (Diyanet Vakfı)',
  };

  static const List<double> speeds = [0.5, 1.0, 1.5, 2.0];

  // Font sizes
  double fontSizeArabic = 24.0;
  double fontSizeTurkish = 16.0;

  int get currentAyahCount => currentAyahs.isNotEmpty ? currentAyahs.length : 7;

  QuranProvider() {
    _initAudioListener();
    _loadLocalProgress();
    _syncWithRemote();
  }

  Future<void> _loadLocalProgress() async {
    try {
      if (Hive.isBoxOpen('quranProgressBox')) {
        final box = Hive.box('quranProgressBox');
        final bookmarks = box.get('bookmarked_ayahs', defaultValue: <int>[]);
        final favSurahs = box.get('bookmarked_surahs', defaultValue: <int>[]);
        _globalBookmarkedAyahs = Set<int>.from(bookmarks);
        bookmarkedSurahs = Set<int>.from(favSurahs);
        lastReadSurah = box.get('last_read_surah', defaultValue: 1);
        lastReadAyah = box.get('last_read_ayah', defaultValue: 1);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _syncWithRemote() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      final data = await Supabase.instance.client
          .from('profiles')
          .select('quran_bookmarks, favorite_surahs, last_quran_surah, last_quran_ayah')
          .eq('id', user.id)
          .maybeSingle();
      if (data != null) {
        if (data['quran_bookmarks'] != null) {
          final remoteBookmarks = List<int>.from(data['quran_bookmarks']);
          _globalBookmarkedAyahs.addAll(remoteBookmarks);
        }
        if (data['favorite_surahs'] != null) {
          final remoteFavs = List<int>.from(data['favorite_surahs']);
          bookmarkedSurahs.addAll(remoteFavs);
        }
        if (data['last_quran_surah'] != null) lastReadSurah = data['last_quran_surah'];
        if (data['last_quran_ayah'] != null) lastReadAyah = data['last_quran_ayah'];

        // Save merged back to local
        if (Hive.isBoxOpen('quranProgressBox')) {
          final box = Hive.box('quranProgressBox');
          box.put('bookmarked_ayahs', _globalBookmarkedAyahs.toList());
          box.put('bookmarked_surahs', bookmarkedSurahs.toList());
          box.put('last_read_surah', lastReadSurah);
          box.put('last_read_ayah', lastReadAyah);
        }
        notifyListeners();
        _saveToRemote(); // push merged back
      }
    } catch (e) {
      debugPrint('Sync remote quran error: $e');
    }
  }

  Future<void> _saveToRemote() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      await Supabase.instance.client.from('profiles').update({
        'quran_bookmarks': _globalBookmarkedAyahs.toList(),
        'favorite_surahs': bookmarkedSurahs.toList(),
        'last_quran_surah': lastReadSurah,
        'last_quran_ayah': lastReadAyah,
      }).eq('id', user.id);
    } catch (e) {
      debugPrint('Save remote quran error: $e');
    }
  }

  Future<void> _saveLocalAndRemote() async {
    if (Hive.isBoxOpen('quranProgressBox')) {
      final box = Hive.box('quranProgressBox');
      box.put('bookmarked_ayahs', _globalBookmarkedAyahs.toList());
      box.put('bookmarked_surahs', bookmarkedSurahs.toList());
      box.put('last_read_surah', lastReadSurah);
      box.put('last_read_ayah', lastReadAyah);
    }
    _saveToRemote();
  }

  void _initAudioListener() {
    _audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        if (isPlaying) {
          if (currentAyahIndex + 1 < currentAyahs.length) {
            playAyah(currentAyahIndex + 1);
          } else {
            stopAudio();
          }
        }
      }
    });
  }

  void toggleSurahBookmark(int surahId) {
    if (bookmarkedSurahs.contains(surahId)) {
      bookmarkedSurahs.remove(surahId);
    } else {
      bookmarkedSurahs.add(surahId);
    }
    _saveLocalAndRemote();
    notifyListeners();
  }

  void loadSurahs() {
    allSurahsData = List.from(QuranData.surahList);
    filteredSurahs = List.from(allSurahsData);
    notifyListeners();
  }

  Future<void> loadAyahs(int surahId) async {
    stopAudio();
    final surahMeta = QuranData.surahList.firstWhere(
      (s) => s['id'] == surahId,
      orElse: () => {'nameTurkish': 'Sure $surahId', 'totalAyahs': 7},
    );
    currentSurahName = surahMeta['nameTurkish'] as String;

    currentAyahs = [];
    notifyListeners();

    try {
      final response = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$surahId/editions/quran-uthmani,tr.diyanet'));
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final arabicAyahs = data['data'][0]['ayahs'];
        final turkishAyahs = data['data'][1]['ayahs'];
        
        final count = surahMeta['totalAyahs'] as int;
        currentAyahs = List.generate(count, (i) {
          final globalNumber = arabicAyahs[i]['number'];
          final audioUrl = 'https://cdn.islamic.network/quran/audio/128/$selectedReciter/$globalNumber.mp3';
          return AyahModel(
            id: globalNumber,
            surahId: surahId,
            numberInSurah: arabicAyahs[i]['numberInSurah'],
            textArabic: arabicAyahs[i]['text'],
            textTurkishMeal: turkishAyahs[i]['text'],
            transliteration: '',
            audioUrl: audioUrl,
            isBookmarked: _globalBookmarkedAyahs.contains(globalNumber),
          );
        });
      } else {
        throw Exception('Failed to load ayahs');
      }
    } catch (e) {
      debugPrint('Quran load error: $e');
      final count = surahMeta['totalAyahs'] as int;
      currentAyahs = List.generate(count, (i) {
        return AyahModel(
          id: i + 1,
          surahId: surahId,
          numberInSurah: i + 1,
          textArabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ - Ayet ${i + 1}',
          textTurkishMeal: '${surahMeta['nameTurkish']} Suresi, ${i + 1}. Ayet (İnternet bağlantısı yok)',
          transliteration: '',
          audioUrl: '',
          isBookmarked: _globalBookmarkedAyahs.contains(i + 1),
        );
      });
    }
    
    currentAyahIndex = 0;
    
    // Check if we are loading the last read surah to restore ayah index
    if (surahId == lastReadSurah && lastReadAyah > 0) {
      currentAyahIndex = (lastReadAyah - 1).clamp(0, currentAyahCount - 1);
    }

    notifyListeners();
  }

  String _getEveryAyahReciter(String reciter) {
    switch (reciter) {
      case 'ar.alafasy':
        return 'Alafasy_128kbps';
      case 'ar.abdulbasitmurattal':
        return 'Abdul_Basit_Murattal_192kbps';
      case 'ar.husary':
        return 'Husary_128kbps';
      case 'ar.abdurrahmaansudais':
        return 'Abdurrahmaan_As-Sudais_192kbps';
      default:
        return 'Alafasy_128kbps';
    }
  }

  List<String> _getAudioFallbackUrls(AyahModel ayah) {
    final surahStr = ayah.surahId.toString().padLeft(3, '0');
    final ayahStr = ayah.numberInSurah.toString().padLeft(3, '0');
    final everyAyahReciter = _getEveryAyahReciter(selectedReciter);

    return [
      'https://cdn.islamic.network/quran/audio/128/$selectedReciter/${ayah.id}.mp3',
      'https://cdn.islamic.network/quran/audio/64/$selectedReciter/${ayah.id}.mp3',
      'https://everyayah.com/data/$everyAyahReciter/$surahStr$ayahStr.mp3',
      'https://mirrors.quranicaudio.com/everyayah/$everyAyahReciter/$surahStr$ayahStr.mp3',
    ];
  }

  Future<void> playAyah(int index) async {
    if (currentAyahs.isEmpty || index >= currentAyahs.length) return;
    currentAyahIndex = index;
    isPlaying = true;
    notifyListeners();

    final urls = _getAudioFallbackUrls(currentAyahs[index]);
    bool success = false;

    for (final url in urls) {
      if (url.isEmpty) continue;
      try {
        await _audioPlayer.setUrl(url);
        await _audioPlayer.setSpeed(playbackSpeed);
        await _audioPlayer.play();
        success = true;
        break; // Successfully loaded and playing!
      } catch (e) {
        debugPrint('Failed to play URL $url: $e, trying fallback...');
      }
    }

    if (!success) {
      debugPrint('All fallback audio URLs failed for ayah ${currentAyahs[index].id}');
      isPlaying = false;
      notifyListeners();
    }
  }

  void togglePlayPause() {
    if (isPlaying) {
      _audioPlayer.pause();
      isPlaying = false;
    } else {
      playAyah(currentAyahIndex);
    }
    notifyListeners();
  }

  void stopAudio() {
    _audioPlayer.stop();
    isPlaying = false;
    notifyListeners();
  }

  void setReciter(String reciterCode) {
    if (selectedReciter == reciterCode) return;
    selectedReciter = reciterCode;
    // Update audioUrls in currentAyahs
    for (var ayah in currentAyahs) {
      ayah.audioUrl = 'https://cdn.islamic.network/quran/audio/128/$selectedReciter/${ayah.id}.mp3';
    }
    if (isPlaying) {
      playAyah(currentAyahIndex);
    } else {
      notifyListeners();
    }
  }

  void setPlaybackSpeed(double speed) {
    playbackSpeed = speed;
    _audioPlayer.setSpeed(speed);
    notifyListeners();
  }

  void searchSurah(String query) {
    if (allSurahsData.isEmpty) loadSurahs();
    if (query.isEmpty) {
      filteredSurahs = List.from(allSurahsData);
    } else {
      filteredSurahs = allSurahsData.where((s) {
        return (s['nameTurkish'] as String).toLowerCase().contains(query.toLowerCase()) ||
               (s['nameArabic'] as String).toLowerCase().contains(query.toLowerCase()) ||
               s['id'].toString() == query;
      }).toList();
    }
    notifyListeners();
  }

  void jumpToAyah(int ayahNum) {
    currentAyahIndex = (ayahNum - 1).clamp(0, currentAyahCount - 1);
    
    // Save last read
    if (currentSurahName.isNotEmpty && currentAyahs.isNotEmpty) {
      lastReadSurah = currentAyahs.first.surahId;
      lastReadAyah = ayahNum;
      _saveLocalAndRemote();
    }
    
    notifyListeners();
  }

  void saveLastReadPosition(int surahId, int ayahId) {
    lastReadSurah = surahId;
    lastReadAyah = ayahId;
    _saveLocalAndRemote();
    notifyListeners();
  }

  void setArabicFontSize(double size) {
    fontSizeArabic = size;
    notifyListeners();
  }

  void setTurkishFontSize(double size) {
    fontSizeTurkish = size;
    notifyListeners();
  }

  void toggleBookmarkByIndex(int index) {
    if (currentAyahs.isEmpty || index >= currentAyahs.length) return;
    
    final globalId = currentAyahs[index].id;
    if (_globalBookmarkedAyahs.contains(globalId)) {
      _globalBookmarkedAyahs.remove(globalId);
      currentAyahs[index].isBookmarked = false;
    } else {
      _globalBookmarkedAyahs.add(globalId);
      currentAyahs[index].isBookmarked = true;
    }
    
    _saveLocalAndRemote();
    notifyListeners();
  }

  bool isAyahBookmarked(int index) {
    if (currentAyahs.isEmpty || index >= currentAyahs.length) return false;
    return _globalBookmarkedAyahs.contains(currentAyahs[index].id);
  }

  String getArabicText(int index) {
    if (currentAyahs.isEmpty || index >= currentAyahs.length) return '';
    return currentAyahs[index].textArabic;
  }

  String getTurkishText(int index) {
    if (currentAyahs.isEmpty || index >= currentAyahs.length) return '';
    return currentAyahs[index].textTurkishMeal;
  }

  void toggleBookmark(AyahModel ayah) {
    final globalId = ayah.id;
    if (_globalBookmarkedAyahs.contains(globalId)) {
      _globalBookmarkedAyahs.remove(globalId);
      ayah.isBookmarked = false;
    } else {
      _globalBookmarkedAyahs.add(globalId);
      ayah.isBookmarked = true;
    }
    _saveLocalAndRemote();
    notifyListeners();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
