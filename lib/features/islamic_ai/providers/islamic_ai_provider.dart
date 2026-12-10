import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/navigation_provider.dart';
import '../../esma/screens/esma_screen.dart';
import '../../imsakiye/screens/imsakiye_screen.dart';
import '../../kaza/screens/kaza_screen.dart';
import '../../mosques/screens/nearby_mosques_screen.dart';
import '../../religious_days/screens/religious_days_screen.dart';
import '../../habit_tracker/screens/habit_tracker_screen.dart';
import '../../achievements/screens/achievements_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../models/chat_message.dart';
import '../services/islamic_ai_service.dart';

class IslamicAiProvider extends ChangeNotifier {
  final IslamicAiService _aiService = IslamicAiService();

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _isChatOpen = false;
  bool _isQiblaActive = false;

  static const List<String> quickPrompts = [
    '🌙 Oruçluyken burun spreyi orucu bozar mı?',
    '🕌 Sabah namazının sünnetini kaçırırsam ne yapmalıyım?',
    '📖 İhlas suresi meali',
    '🕌 İstihare namazı nasıl kılınır?',
    '📿 Zikirmatik nerede?',
    '💧 Abdesti bozan durumlar nelerdir?',
    '💰 Zekat kimlere verilir?',
    '🤲 Ayetel Kürsi meali ve fazileti',
    '🧭 Kıble bulucu nerede?',
    '⏳ Kaza namazı takibi nerede?',
  ];

  IslamicAiProvider() {
    _initWelcomeMessage();
  }

  void _initWelcomeMessage() {
    _messages.add(
      ChatMessage(
        id: 'welcome',
        text: 'Esselâmü aleyküm ve rahmetullâhi ve berekâtüh! 🌙\n\n'
            'Ben **Ezanım Gelişmiş İslami Rehber Yapay Zekası**.\n\n'
            'Artık tüm dini, fıkhi, itikadi, dua, Kur\'an, hadis ve ibadet sorularınızı **doğrudan ve ayrıntılı olarak** yanıtlayabiliyorum; ayrıca önceki mesajlarınızı hatırlayarak devam sorularınızı da anlarım.\n\n'
            'Uygulama içindeki modülleri (örneğin *"Zikirmatik nerede?"*, *"Kıble bulucu nerede?"*) sorduğunuzda sizi tek dokunuşla ilgili ekrana da yönlendiririm.',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isLoading => _isLoading;
  bool get isChatOpen => _isChatOpen;
  bool get isQiblaActive => _isQiblaActive;

  void setChatOpen(bool open) {
    if (_isChatOpen != open) {
      _isChatOpen = open;
      notifyListeners();
    }
  }

  void setQiblaActive(bool active) {
    if (_isQiblaActive != active) {
      _isQiblaActive = active;
      notifyListeners();
    }
  }

  void clearMessages() {
    _messages.clear();
    _initWelcomeMessage();
    notifyListeners();
  }

  Future<void> sendMessage(
    String text, {
    LivePrayerContext? prayerContext,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isLoading) return;

    final history = _messages
        .where((m) => m.id != 'welcome' && !m.isNotice)
        .toList();

    // 1. Add user message
    _messages.add(
      ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: trimmed,
        isUser: true,
        timestamp: DateTime.now(),
      ),
    );
    _isLoading = true;
    notifyListeners();

    try {
      // 2. Fetch intelligent Islamic response with conversation & prayer context
      final response = await _aiService.answerQuestion(
        trimmed,
        history: history,
        prayerContext: prayerContext,
      );
      _messages.add(response);
    } catch (e) {
      _messages.add(
        ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: 'Üzgünüm, bir bağlantı hatası oluştu. Lütfen tekrar sorunuz.',
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Execute navigation actions requested by the AI
  void executeAction(BuildContext context, String actionType) {
    final navProvider = Provider.of<NavigationProvider>(context, listen: false);

    // Close chat bottom sheet/dialog first
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }

    switch (actionType) {
      case 'home':
        navProvider.setIndex(0);
        break;
      case 'quran':
        navProvider.setIndex(1);
        break;
      case 'qibla':
        navProvider.setIndex(2);
        break;
      case 'dhikr':
        navProvider.setIndex(3);
        break;
      case 'profile':
        navProvider.setIndex(4);
        break;
      case 'esma':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const EsmaScreen()));
        break;
      case 'imsakiye':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const ImsakiyeScreen()));
        break;
      case 'kaza':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const KazaScreen()));
        break;
      case 'mosques':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const NearbyMosquesScreen()));
        break;
      case 'religious_days':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const ReligiousDaysScreen()));
        break;
      case 'habits':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const HabitTrackerScreen()));
        break;
      case 'achievements':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const AchievementsScreen()));
        break;
      case 'settings':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
        break;
      default:
        break;
    }
  }
}
