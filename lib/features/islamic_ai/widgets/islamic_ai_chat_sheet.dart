import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/city_data.dart';
import '../../../core/models/location/coordinates_model.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/providers/prayer_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../models/chat_message.dart';
import '../providers/islamic_ai_provider.dart';
import '../services/islamic_ai_service.dart';

import '../../../core/services/navigation_service.dart';
import '../screens/islamic_ai_screen.dart';
import 'formatted_ai_text.dart';

class IslamicAiChatSheet extends StatefulWidget {
  const IslamicAiChatSheet({super.key});

  static Future<void> show(BuildContext context) async {
    final targetContext = NavigationService.currentContext ?? NavigationService.navigatorKey.currentContext ?? context;
    IslamicAiProvider? aiProv;
    try {
      aiProv = Provider.of<IslamicAiProvider>(targetContext, listen: false);
      aiProv.setChatOpen(true);

      await showModalBottomSheet(
        context: targetContext,
        useRootNavigator: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) => const IslamicAiChatSheet(),
      );
    } catch (e) {
      debugPrint('IslamicAiChatSheet error: $e, opening IslamicAiScreen as page');
      if (NavigationService.navigatorKey.currentState != null) {
        NavigationService.navigatorKey.currentState!.push(
          MaterialPageRoute(builder: (_) => const IslamicAiScreen()),
        );
      }
    } finally {
      aiProv?.setChatOpen(false);
    }
  }

  @override
  State<IslamicAiChatSheet> createState() => _IslamicAiChatSheetState();
}

class _IslamicAiChatSheetState extends State<IslamicAiChatSheet> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSend(IslamicAiProvider provider) async {
    final text = _textController.text.trim();
    if (text.isEmpty || provider.isLoading) return;

    final locationProv = Provider.of<LocationProvider>(context, listen: false);
    final prayerProv = Provider.of<PrayerProvider>(context, listen: false);

    _textController.clear();
    _scrollToBottom();

    if (locationProv.currentLocation == null || locationProv.isFetchingGPS) {
      await locationProv.ensureInitialized(timeout: const Duration(seconds: 4));
    }
    final loc = locationProv.currentLocation;
    CoordinatesModel? coords;
    if (loc != null) {
      if (loc.latitude != null && loc.longitude != null) {
        coords = CoordinatesModel(latitude: loc.latitude!, longitude: loc.longitude!);
      } else {
        final cm = CityData.getCoordinatesForCity(loc.city);
        coords = CoordinatesModel(
          latitude: (cm['lat'] as num).toDouble(),
          longitude: (cm['lon'] as num).toDouble(),
        );
      }
      final normLocCity =
          loc.city.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
      final normPrayerCity = prayerProv.currentCity
          .replaceAll('İ', 'i')
          .replaceAll('I', 'ı')
          .toLowerCase();
      if (normLocCity != normPrayerCity) {
        prayerProv.syncWithLocation(coords, city: loc.city);
      }
    }

    final prayerContext = LivePrayerContext(
      todayTimes: prayerProv.todayTimes,
      monthlyTimes: prayerProv.monthlyTimes,
      coordinates: coords,
      city: loc?.city ?? prayerProv.currentCity,
      district: loc?.district ?? '',
      nextPrayerSlot: prayerProv.nextPrayerSlot,
      countdown: prayerProv.countdownNotifier.value,
      hijriDate: prayerProv.hijriDateStr,
    );

    await provider.sendMessage(text, prayerContext: prayerContext);
    if (mounted) {
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final aiProvider = context.watch<IslamicAiProvider>();
    final accentColor = themeProvider.accentColor;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final sheetHeight = MediaQuery.of(context).size.height * 0.88;

    return Container(
      height: sheetHeight,
      margin: EdgeInsets.only(bottom: keyboardHeight),
      decoration: BoxDecoration(
        color: const Color(0xFF141824).withValues(alpha: 0.96),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.2),
            blurRadius: 30,
            spreadRadius: 2,
            offset: const Offset(0, -6),
          ),
          const BoxShadow(
            color: Colors.black87,
            blurRadius: 40,
            offset: Offset(0, -10),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Drag Handle ───────────────────────────────────────────────────
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // ── Header Bar ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                // Glowing Avatar
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        accentColor,
                        accentColor.withValues(alpha: 0.6),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withValues(alpha: 0.4),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.black87,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Ezanım Dini Rehber AI',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: accentColor.withValues(alpha: 0.5),
                                width: 0.8,
                              ),
                            ),
                            child: const Text(
                              'AI',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'İslami Danışman & Uygulama Rehberi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.65),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                // Clear History Button
                IconButton(
                  tooltip: 'Sohbeti Temizle',
                  icon: const Icon(Icons.refresh_rounded, color: Colors.white60, size: 22),
                  onPressed: () {
                    aiProvider.clearMessages();
                  },
                ),
                // Close Button
                IconButton(
                  tooltip: 'Kapat',
                  icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 24),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // ── Scope Notice Banner ───────────────────────────────────────────
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.25),
                width: 0.8,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.verified_outlined,
                  color: accentColor,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Yalnızca İslamiyet, ibadetler ve Ezanım uygulaması sorularına yanıt verir.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Quick Prompt Chips ────────────────────────────────────────────
          SizedBox(
            height: 38,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
              scrollDirection: Axis.horizontal,
              itemCount: IslamicAiProvider.quickPrompts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final prompt = IslamicAiProvider.quickPrompts[index];
                return InkWell(
                  onTap: () {
                    _textController.text = prompt;
                    _handleSend(aiProvider);
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                        width: 0.8,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      prompt,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const Divider(color: Colors.white12, height: 12),

          // ── Messages List ─────────────────────────────────────────────────
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: aiProvider.messages.length + (aiProvider.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == aiProvider.messages.length && aiProvider.isLoading) {
                  return _buildLoadingBubble(accentColor);
                }
                final message = aiProvider.messages[index];
                return _buildMessageItem(message, accentColor, aiProvider);
              },
            ),
          ),

          // ── Input Area ────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: const BoxDecoration(
              color: Color(0xFF10141E),
              border: Border(
                top: BorderSide(color: Colors.white10, width: 1),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                          width: 1,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: _textController,
                        focusNode: _focusNode,
                        keyboardType: TextInputType.text,
                        textCapitalization: TextCapitalization.sentences,
                        enableSuggestions: true,
                        autocorrect: true,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _handleSend(aiProvider),
                        decoration: InputDecoration(
                          hintText: 'Dini bir soru veya uygulama özelliği sorun...',
                          hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 13,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Send Button
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentColor,
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withValues(alpha: 0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.black87, size: 20),
                      onPressed: () => _handleSend(aiProvider),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageItem(ChatMessage message, Color accentColor, IslamicAiProvider aiProvider) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              margin: const EdgeInsets.only(right: 8, top: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [accentColor, accentColor.withValues(alpha: 0.6)],
                ),
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.black87,
                size: 18,
              ),
            ),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.78,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isUser
                    ? accentColor.withValues(alpha: 0.22)
                    : (message.isNotice
                        ? Colors.amber.withValues(alpha: 0.12)
                        : const Color(0xFF1E2433)),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                border: Border.all(
                  color: isUser
                      ? accentColor.withValues(alpha: 0.45)
                      : (message.isNotice
                          ? Colors.amber.withValues(alpha: 0.4)
                          : Colors.white.withValues(alpha: 0.12)),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FormattedAiText(
                    text: message.text,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.95),
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                    boldColor: Colors.white,
                  ),
                  // If there is an action button, display it prominently!
                  if (message.actionTitle != null && message.actionType != null) ...[
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: () {
                        aiProvider.executeAction(context, message.actionType!);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              accentColor,
                              accentColor.withValues(alpha: 0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: accentColor.withValues(alpha: 0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              message.actionIcon ?? Icons.arrow_forward_rounded,
                              color: Colors.black87,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              message.actionTitle!,
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.black54,
                              size: 12,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingBubble(Color accentColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [accentColor, accentColor.withValues(alpha: 0.6)],
              ),
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.black87,
              size: 18,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E2433),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white12,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: accentColor,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Cevap hazırlanıyor...',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
