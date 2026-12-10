import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'core/init/hive_register.dart';
import 'core/providers/location_provider.dart';
import 'core/providers/prayer_provider.dart';
import 'core/providers/quran_provider.dart';
import 'core/providers/qibla_provider.dart';
import 'core/providers/dhikr_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/providers/navigation_provider.dart';
import 'features/habit_tracker/providers/habit_provider.dart';
import 'features/achievements/providers/achievements_provider.dart';
import 'features/recommendations/providers/recommendation_provider.dart';
import 'features/premium/providers/premium_provider.dart';
import 'core/services/notification/notification_service.dart';
import 'core/services/home_widget_service.dart';
import 'core/models/city_data.dart';
import 'core/models/location/coordinates_model.dart';
import 'package:home_widget/home_widget.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/services/ad_service.dart';
import 'core/services/progress_sync_service.dart';
import 'core/constants/supabase_constants.dart';
import 'features/habit_tracker/models/habit_model.dart';
import 'features/settings/widgets/main_shell.dart';
import 'features/auth/screens/auth_screen.dart';
import 'core/services/navigation_service.dart';
import 'features/islamic_ai/providers/islamic_ai_provider.dart';
import 'features/islamic_ai/widgets/islamic_ai_overlay.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await EasyLocalization.ensureInitialized();
  } catch (e) {
    debugPrint('EasyLocalization init error: $e');
  }

  try {
    await initializeDateFormatting('tr_TR', null);
  } catch (e) {
    debugPrint('DateFormatting init error: $e');
  }

  // ── 0. Supabase Initialization ──────────────────────────────────────────
  try {
    await Supabase.initialize(
      url: SupabaseConstants.supabaseUrl,
      publishableKey: SupabaseConstants.supabaseAnonKey,
    );
  } catch (e) {
    debugPrint('Supabase init error: $e');
  }

  // ── 1. Hive local storage ──────────────────────────────────────────────
  try {
    await HiveRegister.init();
  } catch (e) {
    debugPrint('Hive init error: $e');
  }

  // ── 2. Local notifications ─────────────────────────────────────────────
  try {
    await NotificationService().init();
  } catch (e) {
    debugPrint('NotificationService init error: $e');
  }

  // ── 3. Home screen widget ──────────────────────────────────────────────
  try {
    await HomeWidgetService.init();
    HomeWidget.registerInteractivityCallback(backgroundCallback);
  } catch (e) {
    debugPrint('HomeWidget init error: $e');
  }

  // ── 4. AdMob Initialization ────────────────────────────────────────────
  try {
    await AdService.initialize();
  } catch (e) {
    debugPrint('AdService init error: $e');
  }

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Flutter uncaught error: ${details.exceptionAsString()}');
  };

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('tr'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('tr'),
      startLocale: const Locale('tr'),
      useOnlyLangCode: true,
      useFallbackTranslations: true,
      child: const EzanimApp(),
    ),
  );
}

class EzanimApp extends StatelessWidget {
  const EzanimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => PrayerProvider()),
        ChangeNotifierProvider(create: (_) => QuranProvider()),
        ChangeNotifierProvider(create: (_) => QiblaProvider()),
        ChangeNotifierProvider(create: (_) => DhikrProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => HabitProvider()),
        ChangeNotifierProvider(create: (_) => AchievementsProvider()),
        ChangeNotifierProvider(create: (_) => RecommendationProvider()),
        ChangeNotifierProvider(create: (_) => PremiumProvider()),
        ChangeNotifierProvider(create: (_) => IslamicAiProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            navigatorKey: NavigationService.navigatorKey,
            builder: (context, navigatorChild) {
              return IslamicAiOverlay(child: navigatorChild ?? const SizedBox.shrink());
            },
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            debugShowCheckedModeBanner: false,
            title: 'Ezanim',
            themeMode: themeProvider.themeMode == 'System'
                ? ThemeMode.system
                : ThemeMode.dark, // Glassmorphism & Dark are essentially dark mode
            theme: _buildTheme(),
            darkTheme: _buildTheme(),
            home: const _AppBootstrap(),
          );
        },
      ),
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accentGlowCyan,
        secondary: AppColors.accentGlowAmber,
        surface: AppColors.backgroundSlate,
      ),
      textTheme: GoogleFonts.outfitTextTheme(
        ThemeData.dark().textTheme,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColors.accentGlowCyan,
        thumbColor: Colors.white,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.accentGlowCyan : Colors.white38),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.accentGlowCyan.withValues(alpha: 0.4) : Colors.white12),
      ),
      useMaterial3: true,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bootstraps providers that require async initialization before showing UI
// ─────────────────────────────────────────────────────────────────────────────
class _AppBootstrap extends StatefulWidget {
  const _AppBootstrap();

  @override
  State<_AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<_AppBootstrap> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _boot();
    });
  }

  Future<void> _boot() async {
    final locationProvider = context.read<LocationProvider>();
    final prayerProvider = context.read<PrayerProvider>();
    
    // Wait for location provider initial GPS/IP/cached resolution cleanly
    await locationProvider.ensureInitialized(timeout: const Duration(seconds: 6));

    CoordinatesModel initCoords;
    if (locationProvider.currentLocation != null) {
      final loc = locationProvider.currentLocation!;
      if (loc.latitude != null && loc.longitude != null) {
        initCoords = CoordinatesModel(latitude: loc.latitude!, longitude: loc.longitude!);
      } else {
        final cityMap = CityData.getCoordinatesForCity(loc.city);
        initCoords = CoordinatesModel(latitude: cityMap['lat'], longitude: cityMap['lon']);
      }
    } else {
      initCoords = CoordinatesModel(latitude: 41.0082, longitude: 28.9784); // Istanbul
    }
    
    prayerProvider.initialize(initCoords, city: locationProvider.currentLocation?.city ?? 'İstanbul');

    // Automatically sync prayer times whenever location changes (live GPS or manual)
    locationProvider.addListener(() {
      final loc = locationProvider.currentLocation;
      if (loc != null && !locationProvider.isFetchingGPS) {
        final coords = (loc.latitude != null && loc.longitude != null)
            ? CoordinatesModel(latitude: loc.latitude!, longitude: loc.longitude!)
            : CoordinatesModel(
                latitude: CityData.getCoordinatesForCity(loc.city)['lat'],
                longitude: CityData.getCoordinatesForCity(loc.city)['lon'],
              );
        prayerProvider.syncWithLocation(coords, city: loc.city);
      }
    });

    final session = Supabase.instance.client.auth.currentSession;
    if (session != null && mounted) {
      final achProv = context.read<AchievementsProvider>();
      try {
        await ProgressSyncService().pullFromCloud(achProv);
      } catch (e) {
        debugPrint('Cloud pull error on boot: $e');
      }
    }

    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/splash_bg.jpg',
              fit: BoxFit.cover,
            ),
            Container(
              color: Colors.black.withValues(alpha: 0.4), // Darken the background slightly
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/app_logo_dark.png',
                    width: 180,
                    height: 180,
                  ),
                  const SizedBox(height: 32),
                  const CircularProgressIndicator(
                    color: AppColors.accentGlowCyan,
                    strokeWidth: 2.5,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final box = Hive.box('settingsBox');
    final isLoggedIn = box.get('isLoggedIn', defaultValue: false) as bool;
    final isGuest = box.get('isGuest', defaultValue: false) as bool;
    final session = Supabase.instance.client.auth.currentSession;
    
    if (session == null && !isLoggedIn && !isGuest) {
      return const AuthScreen();
    }

    return const MainShell();
  }
}

// ── Inline AppColors reference to avoid import issues in main.dart ──────────
class AppColors {
  static const Color backgroundDark  = Color(0xFF121212);
  static const Color backgroundSlate = Color(0xFF1E1E24);
  static const Color accentGlowCyan  = Color(0xFF00E5FF);
  static const Color accentGlowAmber = Color(0xFFFFC400);
}

// ─────────────────────────────────────────────────────────────────────────────
// Home Widget Background Callback
// ─────────────────────────────────────────────────────────────────────────────
@pragma('vm:entry-point')
Future<void> backgroundCallback(Uri? uri) async {
  if (uri?.host == 'prayer_done') {
    WidgetsFlutterBinding.ensureInitialized();
    await HiveRegister.init();
    
    if (!Hive.isAdapterRegistered(9)) {
      Hive.registerAdapter(HabitModelAdapter());
    }
    final box = await Hive.openBox<HabitModel>('habitBox');
    
    final prayer = uri?.pathSegments.first;
    if (prayer != null) {
      final now = DateTime.now();
      final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      
      HabitModel? todayHabit = box.get(todayStr);
      if (todayHabit == null) {
        todayHabit = HabitModel(dateStr: todayStr);
        await box.put(todayStr, todayHabit);
      }
      
      switch (prayer.toLowerCase()) {
        case 'imsak': todayHabit.imsak = !todayHabit.imsak; break;
        case 'ogle': todayHabit.ogle = !todayHabit.ogle; break;
        case 'ikindi': todayHabit.ikindi = !todayHabit.ikindi; break;
        case 'aksam': todayHabit.aksam = !todayHabit.aksam; break;
        case 'yatsi': todayHabit.yatsi = !todayHabit.yatsi; break;
      }
      todayHabit.save();
      
      // Calculate streak
      int streak = 0;
      DateTime checkDate = now;
      while (true) {
        final str = '${checkDate.year}-${checkDate.month.toString().padLeft(2, '0')}-${checkDate.day.toString().padLeft(2, '0')}';
        final model = box.get(str);
        if (model != null && model.completedCount > 0) {
          streak++;
        } else {
          break;
        }
        checkDate = checkDate.subtract(const Duration(days: 1));
      }
      
      await HomeWidgetService.updateHabitAndQuoteData(
        streak: streak,
        completedCount: todayHabit.completedCount,
        imsakDone: todayHabit.imsak,
        ogleDone: todayHabit.ogle,
        ikindiDone: todayHabit.ikindi,
        aksamDone: todayHabit.aksam,
        yatsiDone: todayHabit.yatsi,
        quote: 'Kalpler ancak Allah’ı anmakla huzur bulur.',
      );
    }
  }
}
