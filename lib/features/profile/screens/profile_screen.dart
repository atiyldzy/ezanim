import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/glass_card.dart';
import '../../achievements/models/achievement_model.dart';
import '../../habit_tracker/providers/habit_provider.dart';
import '../../../core/providers/dhikr_provider.dart';
import '../../achievements/screens/achievements_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../../achievements/providers/achievements_provider.dart';
import '../../premium/screens/premium_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/services/progress_sync_service.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  String _displayName = 'Kullanıcı';
  String _avatarEmoji = '🧑';
  bool _isLoadingProfile = true;
  bool _isSigningIn = false;
  
  int _cloudXp = 0;
  int _cloudLevel = 1;
  int _cloudStreak = 0;
  int _cloudTotalDhikr = 0;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
    Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
      if (mounted && data.session != null) {
        try {
          final box = Hive.box('settingsBox');
          await box.put('isLoggedIn', true);
          await box.put('isGuest', false);
        } catch (e) {
          debugPrint('Hive update error: $e');
        }
        await _authService.syncUserProfile();
        if (mounted) {
          final achProv = context.read<AchievementsProvider>();
          await ProgressSyncService().pullFromCloud(achProv);
          _fetchProfile();
        }
      }
    });
  }

  Future<void> _fetchProfile() async {
    final box = Hive.box('settingsBox');
    final user = Supabase.instance.client.auth.currentUser;
    final cachedName = box.get('userDisplayName') as String?;
    final cachedAvatar = box.get('userAvatarEmoji') as String?;

    if (user != null) {
      final googleName = user.userMetadata?['full_name'] ?? 
                         user.userMetadata?['name'] ?? 
                         user.userMetadata?['preferred_username'] ??
                         (user.email != null ? user.email!.split('@').first : 'Kullanıcı');
      
      final defaultName = cachedName ?? googleName;
      final defaultAvatar = cachedAvatar ?? '🧑';

      if (mounted) {
        setState(() {
          _displayName = defaultName;
          _avatarEmoji = defaultAvatar;
        });
      }

      try {
        final data = await Supabase.instance.client
            .from('profiles')
            .select('display_name, avatar_url, xp, level, streak, total_dhikr')
            .eq('id', user.id)
            .maybeSingle();

        if (data != null && mounted) {
          final dbName = data['display_name'] as String?;
          final dbAvatar = data['avatar_url'] as String?;

          setState(() {
            _displayName = dbName ?? defaultName;
            _avatarEmoji = dbAvatar ?? defaultAvatar;
            _cloudXp = data['xp'] ?? 0;
            _cloudLevel = data['level'] ?? 1;
            _cloudStreak = data['streak'] ?? 0;
            _cloudTotalDhikr = data['total_dhikr'] ?? 0;
            _isLoadingProfile = false;
          });

          if (dbName != null) await box.put('userDisplayName', dbName);
          if (dbAvatar != null) await box.put('userAvatarEmoji', dbAvatar);
        } else {
          // If profile row doesn't exist in Supabase yet, create it now!
          await _authService.syncUserProfile();
          if (mounted) setState(() => _isLoadingProfile = false);
        }
      } catch (e) {
        debugPrint('Profile fetch error: $e');
        if (mounted) setState(() => _isLoadingProfile = false);
      }
    } else {
      if (mounted) {
        setState(() {
          _displayName = cachedName ?? 'guest_user'.tr();
          _avatarEmoji = cachedAvatar ?? '👤';
          _isLoadingProfile = false;
        });
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isSigningIn = true);
    try {
      await _authService.signInWithGoogle();
      
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final box = Hive.box('settingsBox');
        await box.put('isLoggedIn', true);
        await box.put('isGuest', false);

        await _authService.syncUserProfile();

        if (!mounted) return;
        final achProv = context.read<AchievementsProvider>();
        await ProgressSyncService().pullFromCloud(achProv);
        await _fetchProfile();
        
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Google ile başarıyla giriş yapıldı!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Profile Google Login Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Giriş Hatası: $e'),
            duration: const Duration(seconds: 8),
            backgroundColor: Colors.red.shade800,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSigningIn = false);
      }
    }
  }

  void _showEditProfileModal(BuildContext context, ThemeProvider theme) {
    final TextEditingController nameController = TextEditingController(text: _displayName);
    String selectedEmoji = _avatarEmoji;
    final List<String> avatars = ['🧑', '👨', '👩', '🧕', '🧔', '👳‍♂️', '👦', '👧', '✨', '🌙', '🕌', '📖'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'edit_profile'.tr(),
                      style: TextStyle(
                        color: theme.textPrimaryColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: avatars.map((emoji) {
                        final isSelected = emoji == selectedEmoji;
                        return GestureDetector(
                          onTap: () => setModalState(() => selectedEmoji = emoji),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected ? theme.accentColor : theme.accentColor.withValues(alpha: 0.1),
                              border: Border.all(
                                color: isSelected ? theme.accentColor : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Text(emoji, style: const TextStyle(fontSize: 30)),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: nameController,
                      style: TextStyle(color: theme.textPrimaryColor),
                      decoration: InputDecoration(
                        labelText: 'Adınız',
                        labelStyle: TextStyle(color: theme.textSecondaryColor),
                        filled: true,
                        fillColor: theme.cardColor.withValues(alpha: 0.5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final newName = nameController.text.trim();
                          if (newName.isEmpty) return;

                          // 1. Immediately save to local Hive cache & UI State
                          final box = Hive.box('settingsBox');
                          await box.put('userDisplayName', newName);
                          await box.put('userAvatarEmoji', selectedEmoji);

                          if (mounted) {
                            setState(() {
                              _displayName = newName;
                              _avatarEmoji = selectedEmoji;
                            });
                          }

                          // 2. Persist to Supabase Database using upsert
                          final user = Supabase.instance.client.auth.currentUser;
                          if (user != null) {
                            try {
                              await Supabase.instance.client.from('profiles').upsert({
                                'id': user.id,
                                'email': user.email,
                                'display_name': newName,
                                'avatar_url': selectedEmoji,
                                'updated_at': DateTime.now().toIso8601String(),
                              });
                            } catch (e) {
                              debugPrint('Profile update Supabase error: $e');
                            }
                          }

                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                          }

                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text('profile_updated'.tr()),
                              backgroundColor: Colors.green,
                            ));
                            await _fetchProfile();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.accentColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text('save'.tr(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return Consumer3<AchievementsProvider, HabitProvider, DhikrProvider>(
      builder: (context, achProv, habitProv, dhikrProv, child) {
        final themeProvider = context.watch<ThemeProvider>();
        
        // Calculate Stats
        final unlockedAchievements = achProv.achievements.where((a) => a.isUnlocked).toList();
        final recentBadges = unlockedAchievements.reversed.take(6).toList();
        
        // Simple XP calculation: 50 XP per unlocked achievement
        final localXP = unlockedAchievements.length * 50;
        final totalXP = _cloudXp > 0 ? _cloudXp : localXP;
        final currentLevel = _cloudLevel > 1 ? _cloudLevel : (totalXP ~/ 200) + 1;
        final xpInCurrentLevel = totalXP % 200;
        final progress = xpInCurrentLevel / 200.0;
        final currentStreak = _cloudStreak > 0 ? _cloudStreak : habitProv.currentStreak;

        String title = _getUserTitle(currentLevel);

        int totalDhikr = _cloudTotalDhikr > 0 ? _cloudTotalDhikr : dhikrProv.totalDhikrCount;

        return Scaffold(
          body: Container(
            decoration: themeProvider.currentDecoration,
            child: SafeArea(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Profilim',
                            style: TextStyle(
                              color: themeProvider.textPrimaryColor,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => const PremiumScreen()));
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.amber.withValues(alpha: 0.5)),
                                  ),
                                  child: const Icon(Icons.workspace_premium, color: Colors.amber),
                                ),
                              ),
                              GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const SettingsScreen()),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.settings_rounded, color: themeProvider.accentColor),
                            ),
                          ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Avatar & Title Section
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: GlassCard(
                        padding: const EdgeInsets.all(20),
                        borderRadius: BorderRadius.circular(24),
                        child: Column(
                          children: [
                            Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                GestureDetector(
                                  onTap: () => _showEditProfileModal(context, themeProvider),
                                  child: Container(
                                    width: 90,
                                    height: 90,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: themeProvider.accentColor, width: 3),
                                      color: themeProvider.accentColor.withValues(alpha: 0.2),
                                    ),
                                    child: Center(
                                      child: _isLoadingProfile 
                                        ? const CircularProgressIndicator()
                                        : Text(_avatarEmoji, style: const TextStyle(fontSize: 45)),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: themeProvider.accentColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '$currentLevel',
                                    style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                )
                              ],
                            ),
                            const SizedBox(height: 16),
                            GestureDetector(
                              onTap: () => _showEditProfileModal(context, themeProvider),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _displayName,
                                    style: TextStyle(
                                      color: themeProvider.textPrimaryColor,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(Icons.edit, color: themeProvider.textSecondaryColor, size: 18),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              title,
                              style: TextStyle(
                                color: themeProvider.accentColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Seviye $currentLevel • Toplam $totalXP XP',
                              style: TextStyle(
                                color: themeProvider.textSecondaryColor,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Progress Bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 12,
                                backgroundColor: Colors.white.withValues(alpha: 0.1),
                                valueColor: AlwaysStoppedAnimation<Color>(themeProvider.accentColor),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '$xpInCurrentLevel XP',
                                  style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12),
                                ),
                                Text(
                                  '200 XP',
                                  style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Guest Sign-In Banner
                  if (Supabase.instance.client.auth.currentUser == null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                        child: Container(
                          padding: const EdgeInsets.all(1),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: LinearGradient(
                              colors: [
                                Colors.amber.shade400.withValues(alpha: 0.6),
                                themeProvider.accentColor.withValues(alpha: 0.6),
                              ],
                            ),
                          ),
                          child: GlassCard(
                            padding: const EdgeInsets.all(16),
                            borderRadius: BorderRadius.circular(19),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.cloud_sync_rounded, color: Colors.amber, size: 24),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Misafir Modundasınız',
                                        style: TextStyle(
                                          color: themeProvider.textPrimaryColor,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Verilerinizi buluta kaydetmek ve Pro plana geçebilmek için giriş yapın.',
                                        style: TextStyle(
                                          color: themeProvider.textSecondaryColor,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: _isSigningIn ? null : _handleGoogleSignIn,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: themeProvider.accentColor,
                                    foregroundColor: Colors.black87,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 2,
                                  ),
                                  child: _isSigningIn
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black87),
                                        )
                                      : const Text(
                                          'Giriş Yap',
                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Stats Grid
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'İstatistikler',
                            style: TextStyle(
                              color: themeProvider.textPrimaryColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  icon: '🔥',
                                  title: 'Günlük Seri',
                                  value: '$currentStreak Gün',
                                  theme: themeProvider,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  icon: '📿',
                                  title: 'Toplam Zikir',
                                  value: '$totalDhikr',
                                  theme: themeProvider,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  icon: '🏆',
                                  title: 'Kazanılan Rozet',
                                  value: '${unlockedAchievements.length}',
                                  theme: themeProvider,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  icon: '🌟',
                                  title: 'Toplam XP',
                                  value: '$totalXP',
                                  theme: themeProvider,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Badge Showcase
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Rozet Vitrini',
                                style: TextStyle(
                                  color: themeProvider.textPrimaryColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const AchievementsScreen()),
                                  );
                                },
                                child: Text(
                                  'Tümünü Gör',
                                  style: TextStyle(
                                    color: themeProvider.accentColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (recentBadges.isEmpty)
                            GlassCard(
                              padding: const EdgeInsets.all(20),
                              borderRadius: BorderRadius.circular(16),
                              child: Center(
                                child: Text(
                                  'Henüz rozet kazanmadınız.\nGörevleri tamamlayarak vitrininizi doldurun!',
                                  style: TextStyle(color: themeProvider.textSecondaryColor),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          else
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.85,
                              ),
                              itemCount: recentBadges.length,
                              itemBuilder: (context, index) {
                                return _MiniBadgeCard(
                                  item: recentBadges[index],
                                  theme: themeProvider,
                                );
                              },
                            ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _getUserTitle(int level) {
    if (level < 3) return 'Acemi Mümin';
    if (level < 6) return 'Azimli Yolcu';
    if (level < 10) return 'İstikrarlı Zâkir';
    if (level < 15) return 'Gönül Eri';
    if (level < 20) return 'Sadık Kul';
    return 'Rehber Şahsiyet';
  }
}

class _StatCard extends StatelessWidget {
  final String icon;
  final String title;
  final String value;
  final ThemeProvider theme;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: theme.textSecondaryColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color: theme.textPrimaryColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBadgeCard extends StatelessWidget {
  final AchievementModel item;
  final ThemeProvider theme;

  const _MiniBadgeCard({required this.item, required this.theme});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(8),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.accentColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Text(item.icon, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: TextStyle(
              color: theme.textPrimaryColor,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
