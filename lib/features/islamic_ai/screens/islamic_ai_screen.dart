import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/city_data.dart';
import '../../../core/models/location/coordinates_model.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/providers/prayer_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../models/chat_message.dart';
import '../providers/islamic_ai_provider.dart';
import '../services/islamic_ai_service.dart';
import '../widgets/formatted_ai_text.dart';

class IslamicAiScreen extends StatefulWidget {
  const IslamicAiScreen({super.key});

  @override
  State<IslamicAiScreen> createState() => _IslamicAiScreenState();
}

class _IslamicAiScreenState extends State<IslamicAiScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  late IslamicAiProvider _aiProviderRef;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _aiProviderRef = Provider.of<IslamicAiProvider>(context, listen: false);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _aiProviderRef.setChatOpen(true);
      }
    });
  }

  @override
  void dispose() {
    _aiProviderRef.setChatOpen(false);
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
    final isLight = themeProvider.themeMode == 'Light';

    return Scaffold(
      backgroundColor: isLight ? Colors.grey[50] : AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: themeProvider.textPrimaryColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [accentColor, accentColor.withValues(alpha: 0.6)],
                ),
              ),
              child: const Center(
                child: Icon(Icons.auto_awesome, color: Colors.black87, size: 20),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Ezanım Dini Rehber AI',
                        style: TextStyle(
                          color: themeProvider.textPrimaryColor,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.5),
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          'AI',
                          style: TextStyle(
                            color: themeProvider.textPrimaryColor,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'İslami Danışman & Uygulama Rehberi',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sohbeti Temizle',
            icon: Icon(Icons.refresh, color: themeProvider.textSecondaryColor),
            onPressed: () => aiProvider.clearMessages(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Scope Banner
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accentColor.withValues(alpha: 0.25), width: 1),
            ),
            child: Row(
              children: [
                Icon(Icons.verified, color: accentColor, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Yalnızca İslamiyet, ibadetler ve Ezanım uygulaması sorularına yanıt verir.',
                    style: TextStyle(
                      color: themeProvider.textPrimaryColor.withValues(alpha: 0.9),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Quick Prompts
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
                      color: isLight ? Colors.white : AppColors.backgroundSlate,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      prompt,
                      style: TextStyle(
                        color: themeProvider.textSecondaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const Divider(height: 12),

          // Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: aiProvider.messages.length + (aiProvider.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == aiProvider.messages.length && aiProvider.isLoading) {
                  return _buildLoadingBubble(accentColor, isLight);
                }
                final message = aiProvider.messages[index];
                return _buildMessageItem(message, accentColor, aiProvider, isLight, themeProvider);
              },
            ),
          ),

          // Input Box
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: BoxDecoration(
              color: isLight ? Colors.white : AppColors.backgroundSlate,
              border: Border(
                top: BorderSide(color: Colors.grey.withValues(alpha: 0.15), width: 1),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: isLight ? Colors.grey[100] : const Color(0xFF161F30),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.grey.withValues(alpha: 0.2),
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
                        style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 14),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _handleSend(aiProvider),
                        decoration: InputDecoration(
                          hintText: 'Dini bir soru veya özellik sorun...',
                          hintStyle: TextStyle(
                            color: themeProvider.textSecondaryColor,
                            fontSize: 13,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentColor,
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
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

  Widget _buildMessageItem(
    ChatMessage message,
    Color accentColor,
    IslamicAiProvider aiProvider,
    bool isLight,
    ThemeProvider themeProvider,
  ) {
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
              child: const Icon(Icons.auto_awesome, color: Colors.black87, size: 18),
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
                        ? Colors.amber.withValues(alpha: 0.15)
                        : (isLight ? Colors.white : AppColors.backgroundSlate)),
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
                          : Colors.grey.withValues(alpha: 0.2)),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FormattedAiText(
                    text: message.text,
                    style: TextStyle(
                      color: themeProvider.textPrimaryColor,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                  if (message.actionTitle != null && message.actionType != null) ...[
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: () {
                        aiProvider.executeAction(context, message.actionType!);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              message.actionIcon ?? Icons.arrow_forward,
                              color: Colors.black87,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              message.actionTitle!,
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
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

  Widget _buildLoadingBubble(Color accentColor, bool isLight) {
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
            child: const Icon(Icons.auto_awesome, color: Colors.black87, size: 18),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isLight ? Colors.white : AppColors.backgroundSlate,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2, color: accentColor),
                ),
                const SizedBox(width: 10),
                const Text('Cevap hazırlanıyor...', style: TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
