import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/providers/prayer_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/models/city_data.dart';
import '../../../core/models/location/coordinates_model.dart' as import_coords;
import '../../../core/theme/glass_card.dart';
import '../../../core/theme/app_colors.dart';
import '../../weather/models/weather_model.dart' as import_weather;
import '../../weather/services/weather_service.dart' as import_weather;

class LocationHeaderWidget extends StatelessWidget {
  const LocationHeaderWidget({super.key});

  void _showCitySelection(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => const _CitySelectionSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Consumer<LocationProvider>(
      builder: (context, locationProvider, child) {
        final loc = locationProvider.currentLocation;
        final title = loc != null ? '${loc.district}, ${loc.city}' : 'Konum Bulunuyor...';
        final isGps = loc?.isAutoLocation ?? false;

        return GestureDetector(
          onTap: () => _showCitySelection(context),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            borderRadius: BorderRadius.circular(20),
            child: Row(
              children: [
                Icon(Icons.location_on, color: themeProvider.accentColor, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: themeProvider.textPrimaryColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            isGps ? Icons.gps_fixed : Icons.edit_location,
                            color: themeProvider.textSecondaryColor,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              isGps ? 'GPS Konumu' : 'Manuel Seçim',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: themeProvider.textSecondaryColor,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (loc != null) _WeatherWidget(city: loc.city),
                const SizedBox(width: 8),
                if (locationProvider.isFetchingGPS)
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: themeProvider.textPrimaryColor, strokeWidth: 2),
                  )
                else
                  Icon(Icons.keyboard_arrow_down, color: themeProvider.textPrimaryColor),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WeatherWidget extends StatefulWidget {
  final String city;
  const _WeatherWidget({required this.city});

  @override
  State<_WeatherWidget> createState() => _WeatherWidgetState();
}

class _WeatherWidgetState extends State<_WeatherWidget> {
  Future<import_weather.WeatherModel?>? _weatherFuture;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  @override
  void didUpdateWidget(covariant _WeatherWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.city != widget.city) {
      _fetchWeather();
    }
  }

  void _fetchWeather() {
    final cityData = CityData.turkeyProvinces.firstWhere(
      (c) => c['city'] == widget.city,
      orElse: () => {'lat': 41.0082, 'lon': 28.9784}, // Default Istanbul
    );
    _weatherFuture = import_weather.WeatherService.getWeather(
      cityData['lat'] as double,
      cityData['lon'] as double,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context);
    return FutureBuilder<import_weather.WeatherModel?>(
      future: _weatherFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            width: 30,
            height: 30,
            child: CircularProgressIndicator(strokeWidth: 2),
          );
        }
        if (!snapshot.hasData || snapshot.data == null) {
          return const SizedBox.shrink();
        }
        final weather = snapshot.data!;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: theme.accentColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                weather.weatherIcon,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(width: 4),
              Text(
                '${weather.temperature.round()}°',
                style: TextStyle(
                  color: theme.textPrimaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CitySelectionSheet extends StatefulWidget {
  const _CitySelectionSheet();

  @override
  State<_CitySelectionSheet> createState() => _CitySelectionSheetState();
}

class _CitySelectionSheetState extends State<_CitySelectionSheet> {
  final List<Map<String, dynamic>> _allCities = CityData.turkeyProvinces;
  List<Map<String, dynamic>> _filteredCities = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredCities = List.from(_allCities);
    _filteredCities.sort((a, b) => a['city'].compareTo(b['city']));
  }

  void _filterCities(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCities = List.from(_allCities);
      } else {
        _filteredCities = _allCities
            .where((c) => c['city'].toString().toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
      _filteredCities.sort((a, b) => a['city'].compareTo(b['city']));
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: AppColors.backgroundSlate,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white30, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          const Text('Şehir Seçimi', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filterCities,
              decoration: const InputDecoration(
                hintText: 'Şehir ara...',
                hintStyle: TextStyle(color: Colors.white54),
                prefixIcon: Icon(Icons.search, color: Colors.white54),
                filled: true,
                fillColor: Colors.black26,
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16)), borderSide: BorderSide.none),
              ),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: Consumer<LocationProvider>(
              builder: (context, locProv, child) {
                return ListTile(
                  title: const Text('📍 Canlı Konum (GPS) Kullan', style: TextStyle(color: AppColors.accentGlowAmber, fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    locProv.isFetchingGPS ? 'Konum bulunuyor...' : 'Otomatik konum tespiti için dokunun', 
                    style: const TextStyle(color: Colors.white54, fontSize: 12)
                  ),
                  tileColor: AppColors.accentGlowAmber.withValues(alpha: 0.1),
                  onTap: () async {
                    if (locProv.isFetchingGPS) return;
                    await locProv.updateToGPSLocation();
                    if (!context.mounted) return;
                    
                    if (locProv.currentLocation != null && locProv.currentLocation!.isAutoLocation && locProv.errorMessage.isEmpty) {
                      final prayerProv = context.read<PrayerProvider>();
                      final loc = locProv.currentLocation!;
                      final coords = (loc.latitude != null && loc.longitude != null)
                          ? import_coords.CoordinatesModel(latitude: loc.latitude!, longitude: loc.longitude!)
                          : import_coords.CoordinatesModel(
                              latitude: CityData.getCoordinatesForCity(loc.city)['lat'],
                              longitude: CityData.getCoordinatesForCity(loc.city)['lon'],
                            );
                      prayerProv.syncWithLocation(coords, city: loc.city);
                      Navigator.pop(context);
                    } else if (locProv.errorMessage.isNotEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(locProv.errorMessage)));
                    }
                  },
                  trailing: locProv.isFetchingGPS 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accentGlowAmber)) 
                    : const Icon(Icons.my_location, color: AppColors.accentGlowAmber),
                );
              },
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredCities.length,
              itemBuilder: (context, index) {
                final cityData = _filteredCities[index];
                final cityName = cityData['city'] as String;
                return Material(
                  color: Colors.transparent,
                  child: ListTile(
                    title: Text(cityName, style: const TextStyle(color: Colors.white)),
                    subtitle: const Text('Türkiye', style: TextStyle(color: Colors.white54)),
                    leading: const Icon(Icons.location_city, color: AppColors.accentGlowAmber),
                    onTap: () async {
                    // Update location
                    final locProv = context.read<LocationProvider>();
                    await locProv.selectManualCity(cityName, cityName);
                    
                    if (!context.mounted) return;
                    // Update prayer times with new coordinates
                    final prayerProv = context.read<PrayerProvider>();
                    import_coords.CoordinatesModel coords = import_coords.CoordinatesModel(
                      latitude: cityData['lat'], 
                      longitude: cityData['lon']
                    );
                    prayerProv.syncWithLocation(coords, city: cityName);

                    Navigator.pop(context);
                  },
                ),
              );
            },
            ),
          ),
        ],
      ),
    );
  }
}
