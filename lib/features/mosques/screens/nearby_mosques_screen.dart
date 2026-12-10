import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/models/city_data.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../models/mosque_model.dart';
import '../services/mosque_service.dart';

enum ViewMode { split, mapOnly, listOnly }

class NearbyMosquesScreen extends StatefulWidget {
  const NearbyMosquesScreen({super.key});

  @override
  State<NearbyMosquesScreen> createState() => _NearbyMosquesScreenState();
}

class _NearbyMosquesScreenState extends State<NearbyMosquesScreen> {
  final MosqueService _mosqueService = MosqueService();
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  List<MosqueModel> _allMosques = [];
  List<MosqueModel> _filteredMosques = [];
  bool _isLoading = true;
  String _errorMessage = '';
  
  // Current active location for search
  double? _activeLat;
  double? _activeLon;
  String _activeLocationName = 'Konum alınıyor...';
  bool _isUsingLiveGps = true;
  
  // Search parameters
  double _selectedRadiusKm = 5.0;
  final List<double> _radiusOptions = [2.0, 5.0, 10.0, 25.0];
  ViewMode _viewMode = ViewMode.split;
  MosqueModel? _selectedMosque;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initLocationAndFetch();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      setState(() {
        _filteredMosques = List.from(_allMosques);
      });
    } else {
      setState(() {
        _filteredMosques = _allMosques.where((m) {
          final inName = m.name.toLowerCase().contains(query);
          final inAddress = m.address.toLowerCase().contains(query);
          return inName || inAddress;
        }).toList();
      });
    }
  }

  /// Initialize location: Prioritizes real live device GPS with accurate fallback to user's selected city
  Future<void> _initLocationAndFetch({bool forceGps = false}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final locationProvider = Provider.of<LocationProvider>(context, listen: false);
    final userAppLoc = locationProvider.currentLocation;

    // 1. Immediately set initial coordinates from user's current app location (e.g. Mersin, Sivas)
    // so the app never incorrectly defaults to Istanbul!
    if (userAppLoc != null && userAppLoc.city.isNotEmpty) {
      final initialCity = userAppLoc.city;
      final initialDistrict = userAppLoc.district;
      final cityMap = CityData.getCoordinatesForCity(initialCity);
      _activeLat = (cityMap['lat'] as num).toDouble();
      _activeLon = (cityMap['lon'] as num).toDouble();
      _activeLocationName = (initialDistrict.isNotEmpty && initialDistrict != 'Bilinmiyor')
          ? '$initialCity / $initialDistrict'
          : initialCity;
      _isUsingLiveGps = userAppLoc.isAutoLocation;
    }

    try {
      // 2. Check if device location service (GPS) is turned on
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (forceGps) {
          await Geolocator.openLocationSettings();
          serviceEnabled = await Geolocator.isLocationServiceEnabled();
        }
        if (!serviceEnabled) {
          await _fallbackToUserOrSavedLocation(
            notice: 'Cihaz GPS servisi kapalı. Lütfen bildirim panelinden konumu açınız.',
          );
          return;
        }
      }

      // 3. Check & Request Location Permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          await _fallbackToUserOrSavedLocation(
            notice: 'Cihaz konum izni verilmedi. Şehir konumu kullanılıyor.',
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (forceGps) {
          await Geolocator.openAppSettings();
        }
        await _fallbackToUserOrSavedLocation(
          notice: 'Konum izni kalıcı kapalı. Ayarlardan izin verebilirsiniz.',
        );
        return;
      }

      // 4. Actively fetch real live position from device hardware sensor
      Position? livePosition;

      // Try fast high-accuracy first
      try {
        livePosition = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 12),
          ),
        );
      } catch (e) {
        debugPrint('High accuracy GPS timeout, trying fallback: $e');
      }

      // If high accuracy timed out (e.g. indoors), try last known position or medium accuracy
      livePosition ??= await Geolocator.getLastKnownPosition();

      if (livePosition == null) {
        try {
          livePosition = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 8),
            ),
          );
        } catch (_) {}
      }

      // 5. If we received valid device GPS coordinates:
      if (livePosition != null) {
        final double rawLat = livePosition.latitude;
        final double rawLon = livePosition.longitude;

        // Check if GPS coordinates are within Turkey: Lat [35.0, 43.0], Lon [25.0, 45.0]
        final bool isInsideTurkey = (rawLat >= 35.0 && rawLat <= 43.0 && rawLon >= 25.0 && rawLon <= 45.0);

        if (isInsideTurkey) {
          _activeLat = rawLat;
          _activeLon = rawLon;
          _isUsingLiveGps = true;

          String resolvedTitle = 'Canlı GPS (${rawLat.toStringAsFixed(3)}, ${rawLon.toStringAsFixed(3)})';
          String? resolvedCity;
          String? resolvedDistrict;

          try {
            final placemarks = await Geocoding().placemarkFromCoordinates(rawLat, rawLon);
            if (placemarks.isNotEmpty) {
              final p = placemarks.first;
              resolvedDistrict = p.subAdministrativeArea ?? p.locality ?? '';
              resolvedCity = p.administrativeArea ?? '';
              if (resolvedDistrict.isNotEmpty && resolvedCity.isNotEmpty) {
                resolvedTitle = '$resolvedCity / $resolvedDistrict';
              } else if (resolvedCity.isNotEmpty) {
                resolvedTitle = resolvedCity;
              }
            }
          } catch (e) {
            debugPrint('Placemark geocoding error: $e');
          }

          if (resolvedCity == null || resolvedCity.isEmpty) {
            final closest = CityData.findClosestCity(rawLat, rawLon);
            resolvedCity = closest['city'] as String;
            resolvedTitle = '$resolvedCity (Canlı GPS)';
          }

          if (mounted) {
            setState(() {
              _activeLocationName = resolvedTitle;
            });
          }

          await _loadMosquesForCoordinates(
            _activeLat!,
            _activeLon!,
            cityHint: resolvedCity,
            districtHint: resolvedDistrict,
          );
          return;
        } else {
          // Device GPS is outside Turkey (e.g. Android Emulator default Mountain View, USA)
          debugPrint('Device GPS is outside Turkey ($rawLat, $rawLon). Falling back to active city.');
          await _fallbackToUserOrSavedLocation(
            notice: 'Cihaz konumu Türkiye dışında göründüğünden seçili şehir merkezindeki camiler listelendi.',
          );
          return;
        }
      }

      // 6. If device GPS returned null, smoothly fall back to user's saved/active location
      await _fallbackToUserOrSavedLocation();
    } catch (e) {
      debugPrint('General location error: $e');
      await _fallbackToUserOrSavedLocation();
    }
  }


  /// Fallback to the user's active city from the home screen / settings (e.g. Mersin, Sivas, Yozgat)
  Future<void> _fallbackToUserOrSavedLocation({String? notice}) async {
    final locationProvider = Provider.of<LocationProvider>(context, listen: false);
    final loc = locationProvider.currentLocation;
    final cityName = (loc != null && loc.city.isNotEmpty) ? loc.city : 'Mersin';
    final districtName = (loc != null && loc.district.isNotEmpty && loc.district != 'Bilinmiyor')
        ? loc.district
        : cityName;

    final cityCoords = CityData.getCoordinatesForCity(cityName);
    _activeLat = (cityCoords['lat'] as num).toDouble();
    _activeLon = (cityCoords['lon'] as num).toDouble();
    _isUsingLiveGps = false;
    _activeLocationName = (districtName.isNotEmpty && districtName != cityName)
        ? '$cityName / $districtName'
        : cityName;

    if (mounted && notice != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(notice),
          duration: const Duration(seconds: 4),
          backgroundColor: AppColors.backgroundSlate,
          action: SnackBarAction(
            label: 'GPS Aç',
            textColor: AppColors.accentGlowCyan,
            onPressed: () => Geolocator.openLocationSettings(),
          ),
        ),
      );
    }

    await _loadMosquesForCoordinates(
      _activeLat!,
      _activeLon!,
      cityHint: cityName,
      districtHint: districtName,
    );
  }

  /// Core mosque loading function using MosqueService
  Future<void> _loadMosquesForCoordinates(
    double lat,
    double lon, {
    String? cityHint,
    String? districtHint,
  }) async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final results = await _mosqueService.fetchNearbyMosques(
        lat: lat,
        lon: lon,
        radiusKm: _selectedRadiusKm,
        cityHint: cityHint,
        districtHint: districtHint,
      );

      if (!mounted) return;

      setState(() {
        _allMosques = results;
        _filteredMosques = List.from(results);
        _isLoading = false;
        if (results.isEmpty) {
          _errorMessage = 'Seçilen mesafede cami bulunamadı. Yarıçapı artırmayı deneyebilirsiniz.';
        }
      });

      // Move map to center
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          _mapController.move(LatLng(lat, lon), 14.0);
        } catch (_) {}
      });
    } catch (e) {
      debugPrint('Error loading mosques: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Camiler yüklenirken bir sorun oluştu. Lütfen bağlantınızı kontrol edip tekrar deneyin.';
        });
      }
    }
  }

  /// Select manual city from all 81 provinces of Turkey
  void _showCitySelectionDialog() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final searchController = TextEditingController();
    List<Map<String, dynamic>> filteredCities = List.from(CityData.turkeyProvinces);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogContext, setModalState) {
            final isLight = themeProvider.themeMode == 'Light';
            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: isLight ? Colors.white : AppColors.backgroundSlate,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Şehir Seçin (Türkiye)',
                        style: TextStyle(
                          color: themeProvider.textPrimaryColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: themeProvider.textSecondaryColor),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Current Live GPS quick button
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: themeProvider.accentColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.my_location, color: themeProvider.accentColor, size: 22),
                    ),
                    title: Text(
                      'Canlı Konumumu Kullan (GPS)',
                      style: TextStyle(
                        color: themeProvider.accentColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'Cihazınızın o anki gerçek konumuna göre arar',
                      style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _initLocationAndFetch();
                    },
                  ),
                  const Divider(),
                  // Search Bar for cities
                  TextField(
                    controller: searchController,
                    style: TextStyle(color: themeProvider.textPrimaryColor),
                    decoration: InputDecoration(
                      hintText: 'Şehir ara... (Örn: Sivas, Yozgat, Mersin)',
                      hintStyle: TextStyle(color: themeProvider.textSecondaryColor),
                      prefixIcon: Icon(Icons.search, color: themeProvider.accentColor),
                      filled: true,
                      fillColor: isLight ? Colors.grey[100] : AppColors.backgroundDark,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onChanged: (val) {
                      setModalState(() {
                        final q = val.toLowerCase().trim();
                        filteredCities = CityData.turkeyProvinces.where((item) {
                          final c = (item['city'] ?? '').toString().toLowerCase();
                          return c.contains(q);
                        }).toList();
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredCities.length,
                      itemBuilder: (context, idx) {
                        final cityItem = filteredCities[idx];
                        final cityName = cityItem['city'] as String;
                        final cLat = (cityItem['lat'] as num).toDouble();
                        final cLon = (cityItem['lon'] as num).toDouble();

                        return ListTile(
                          leading: Icon(Icons.location_city, color: themeProvider.accentColor, size: 22),
                          title: Text(
                            cityName,
                            style: TextStyle(
                              color: themeProvider.textPrimaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          trailing: Icon(Icons.chevron_right, color: themeProvider.textSecondaryColor, size: 18),
                          onTap: () {
                            Navigator.pop(ctx);
                            setState(() {
                              _activeLat = cLat;
                              _activeLon = cLon;
                              _activeLocationName = cityName;
                              _isUsingLiveGps = false;
                            });
                            _loadMosquesForCoordinates(cLat, cLon, cityHint: cityName);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Launch navigation in external map apps
  Future<void> _openNavigation(double lat, double lon) async {
    final googleMapsUrl = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lon');
    try {
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      } else {
        final geoUrl = Uri.parse('geo:$lat,$lon?q=$lat,$lon');
        if (await canLaunchUrl(geoUrl)) {
          await launchUrl(geoUrl, mode: LaunchMode.externalApplication);
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Harita uygulaması açılamadı.')),
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Navigation launch error: $e');
    }
  }

  /// Focus on a mosque on map and show detail sheet
  void _focusOnMosque(MosqueModel mosque, ThemeProvider themeProvider) {
    setState(() {
      _selectedMosque = mosque;
    });

    try {
      _mapController.move(LatLng(mosque.lat, mosque.lon), 16.5);
    } catch (_) {}

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        final isLight = themeProvider.themeMode == 'Light';
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isLight ? Colors.white : AppColors.backgroundSlate,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: themeProvider.accentColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.mosque, size: 36, color: themeProvider.accentColor),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mosque.name,
                          style: TextStyle(
                            color: themeProvider.textPrimaryColor,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: themeProvider.accentColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                mosque.formattedDistance,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(Icons.directions_walk, size: 16, color: themeProvider.textSecondaryColor),
                            const SizedBox(width: 4),
                            Text(
                              mosque.walkingTime,
                              style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12),
                            ),
                            const SizedBox(width: 8),
                            Icon(Icons.directions_car, size: 16, color: themeProvider.textSecondaryColor),
                            const SizedBox(width: 4),
                            Text(
                              mosque.drivingTime,
                              style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (mosque.address.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isLight ? Colors.grey[100] : AppColors.backgroundDark,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.place_outlined, size: 20, color: themeProvider.accentColor),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          mosque.address,
                          style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openNavigation(mosque.lat, mosque.lon);
                      },
                      icon: const Icon(Icons.directions, color: Colors.white),
                      label: const Text(
                        'Yol Tarifi Al',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeProvider.accentColor,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isLight = themeProvider.themeMode == 'Light';
    final LatLng centerPoint = (_activeLat != null && _activeLon != null)
        ? LatLng(_activeLat!, _activeLon!)
        : const LatLng(39.9208, 32.8541); // default Ankara center

    return Scaffold(
      backgroundColor: isLight ? Colors.grey[50] : AppColors.backgroundDark,
      appBar: AppBar(
        title: Text(
          'nearby_mosques'.tr(),
          style: TextStyle(
            color: themeProvider.textPrimaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Yenile',
            icon: Icon(Icons.refresh, color: themeProvider.accentColor),
            onPressed: () {
              if (_activeLat != null && _activeLon != null) {
                _loadMosquesForCoordinates(_activeLat!, _activeLon!);
              } else {
                _initLocationAndFetch();
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Location Bar & City Picker
          _buildLocationHeader(themeProvider, isLight),

          // 2. Search & Radius Chips
          _buildSearchAndFilters(themeProvider, isLight),

          // 3. Main Content (Map & Mosque List)
          Expanded(
            child: _isLoading
                ? _buildLoadingState(themeProvider)
                : _errorMessage.isNotEmpty && _filteredMosques.isEmpty
                    ? _buildErrorState(themeProvider, isLight)
                    : _buildContent(themeProvider, isLight, centerPoint),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationHeader(ThemeProvider themeProvider, bool isLight) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isLight ? Colors.white : AppColors.backgroundSlate,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: themeProvider.accentColor.withValues(alpha: 0.25),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (_isUsingLiveGps ? Colors.green : themeProvider.accentColor).withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isUsingLiveGps ? Icons.gps_fixed : Icons.location_on,
              color: _isUsingLiveGps ? Colors.green : themeProvider.accentColor,
              size: 18,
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
                      _isUsingLiveGps ? 'Canlı Konum' : 'Seçili Şehir',
                      style: TextStyle(
                        color: _isUsingLiveGps ? Colors.green : themeProvider.accentColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _isUsingLiveGps ? Colors.green : themeProvider.accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                Text(
                  _activeLocationName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: themeProvider.textPrimaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // Live GPS fetch button
          IconButton(
            tooltip: 'Canlı Cihaz Konumu (GPS) Al',
            icon: const Icon(Icons.my_location, size: 18, color: Colors.green),
            style: IconButton.styleFrom(
              backgroundColor: Colors.green.withValues(alpha: 0.15),
              padding: const EdgeInsets.all(8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => _initLocationAndFetch(forceGps: true),
          ),
          const SizedBox(width: 6),
          // Change city button
          TextButton.icon(
            onPressed: _showCitySelectionDialog,
            icon: Icon(Icons.swap_horiz, size: 16, color: themeProvider.accentColor),
            label: Text(
              'Şehir Seç',
              style: TextStyle(
                color: themeProvider.accentColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            style: TextButton.styleFrom(
              backgroundColor: themeProvider.accentColor.withValues(alpha: 0.1),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildSearchAndFilters(ThemeProvider themeProvider, bool isLight) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          // Search box
          SizedBox(
            height: 40,
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Cami adına göre filtrele...',
                hintStyle: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 13),
                prefixIcon: Icon(Icons.search, size: 18, color: themeProvider.accentColor),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 16),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                filled: true,
                fillColor: isLight ? Colors.white : AppColors.backgroundSlate,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Radius chips & View mode
          Row(
            children: [
              Text(
                'Mesafe:',
                style: TextStyle(
                  color: themeProvider.textSecondaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _radiusOptions.map((radius) {
                      final isSelected = _selectedRadiusKm == radius;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text('${radius.toInt()} km'),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected && _selectedRadiusKm != radius) {
                              setState(() {
                                _selectedRadiusKm = radius;
                              });
                              if (_activeLat != null && _activeLon != null) {
                                _loadMosquesForCoordinates(_activeLat!, _activeLon!);
                              }
                            }
                          },
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : themeProvider.textPrimaryColor,
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          selectedColor: themeProvider.accentColor,
                          backgroundColor: isLight ? Colors.white : AppColors.backgroundSlate,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              // View mode switch buttons
              Container(
                decoration: BoxDecoration(
                  color: isLight ? Colors.white : AppColors.backgroundSlate,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildViewModeIcon(Icons.vertical_split, ViewMode.split, themeProvider),
                    _buildViewModeIcon(Icons.map, ViewMode.mapOnly, themeProvider),
                    _buildViewModeIcon(Icons.list, ViewMode.listOnly, themeProvider),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildViewModeIcon(IconData icon, ViewMode mode, ThemeProvider themeProvider) {
    final isSelected = _viewMode == mode;
    return InkWell(
      onTap: () {
        setState(() {
          _viewMode = mode;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isSelected ? themeProvider.accentColor.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 18,
          color: isSelected ? themeProvider.accentColor : themeProvider.textSecondaryColor,
        ),
      ),
    );
  }

  Widget _buildContent(ThemeProvider themeProvider, bool isLight, LatLng centerPoint) {
    switch (_viewMode) {
      case ViewMode.mapOnly:
        return _buildMapView(themeProvider, centerPoint);
      case ViewMode.listOnly:
        return _buildListView(themeProvider, isLight);
      case ViewMode.split:
        return Column(
          children: [
            Expanded(
              flex: 5,
              child: _buildMapView(themeProvider, centerPoint),
            ),
            Expanded(
              flex: 5,
              child: _buildListView(themeProvider, isLight),
            ),
          ],
        );
    }
  }

  Widget _buildMapView(ThemeProvider themeProvider, LatLng centerPoint) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: centerPoint,
            initialZoom: 14.0,
            minZoom: 5.0,
            maxZoom: 18.0,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.ezanim.app',
            ),
            MarkerLayer(
              markers: [
                // User Location Marker
                if (_activeLat != null && _activeLon != null)
                  Marker(
                    point: LatLng(_activeLat!, _activeLon!),
                    width: 44,
                    height: 44,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blue.withValues(alpha: 0.25),
                          ),
                        ),
                        Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blue,
                          ),
                          child: const Icon(Icons.person, color: Colors.white, size: 14),
                        ),
                      ],
                    ),
                  ),
                // Mosque Markers
                ..._filteredMosques.map((mosque) {
                  final isSelected = _selectedMosque?.id == mosque.id;
                  return Marker(
                    point: LatLng(mosque.lat, mosque.lon),
                    width: isSelected ? 48 : 38,
                    height: isSelected ? 48 : 38,
                    child: GestureDetector(
                      onTap: () => _focusOnMosque(mosque, themeProvider),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? themeProvider.accentColor : Colors.white,
                          border: Border.all(
                            color: isSelected ? Colors.white : themeProvider.accentColor,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.mosque,
                          color: isSelected ? Colors.white : themeProvider.accentColor,
                          size: isSelected ? 26 : 20,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ],
        ),
        // My Location Button
        Positioned(
          right: 14,
          bottom: 14,
          child: FloatingActionButton.small(
            backgroundColor: themeProvider.accentColor,
            elevation: 4,
            child: const Icon(Icons.my_location, color: Colors.white, size: 20),
            onPressed: () {
              if (_activeLat != null && _activeLon != null) {
                _mapController.move(LatLng(_activeLat!, _activeLon!), 14.5);
              }
            },
          ),
        ),
        // Found Count Badge
        Positioned(
          left: 14,
          top: 14,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${_filteredMosques.length} Cami Bulundu',
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildListView(ThemeProvider themeProvider, bool isLight) {
    if (_filteredMosques.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off, size: 48, color: themeProvider.textSecondaryColor),
              const SizedBox(height: 12),
              Text(
                'Aradığınız kriterlere uygun cami bulunamadı.',
                textAlign: TextAlign.center,
                style: TextStyle(color: themeProvider.textPrimaryColor, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Yarıçapı 10 km veya 25 km yaparak daha geniş tarayabilirsiniz.',
                textAlign: TextAlign.center,
                style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedRadiusKm = 25.0;
                  });
                  if (_activeLat != null && _activeLon != null) {
                    _loadMosquesForCoordinates(_activeLat!, _activeLon!);
                  }
                },
                icon: const Icon(Icons.zoom_out_map, size: 16),
                label: const Text('Yarıçapı 25 km Yap'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeProvider.accentColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: isLight ? Colors.white : AppColors.backgroundSlate,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        itemCount: _filteredMosques.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final mosque = _filteredMosques[index];
          return _buildMosqueCard(mosque, themeProvider, isLight);
        },
      ),
    );
  }

  Widget _buildMosqueCard(MosqueModel mosque, ThemeProvider themeProvider, bool isLight) {
    return InkWell(
      onTap: () => _focusOnMosque(mosque, themeProvider),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isLight ? Colors.grey[50] : const Color(0xFF161F30),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.grey.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: themeProvider.accentColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.mosque, color: themeProvider.accentColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mosque.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: themeProvider.textPrimaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (mosque.address.isNotEmpty)
                    Text(
                      mosque.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: themeProvider.textSecondaryColor,
                        fontSize: 12,
                      ),
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: themeProvider.accentColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          mosque.formattedDistance,
                          style: TextStyle(
                            color: themeProvider.accentColor,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.directions_walk, size: 14, color: themeProvider.textSecondaryColor),
                      const SizedBox(width: 2),
                      Text(
                        mosque.walkingTime,
                        style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.directions, color: themeProvider.accentColor),
              tooltip: 'Yol Tarifi Al',
              onPressed: () => _openNavigation(mosque.lat, mosque.lon),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(ThemeProvider themeProvider) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            color: themeProvider.accentColor,
            strokeWidth: 3,
          ),
          const SizedBox(height: 16),
          Text(
            'En yakın camiler tespit ediliyor...',
            style: TextStyle(
              color: themeProvider.textPrimaryColor,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _activeLocationName,
            style: TextStyle(
              color: themeProvider.textSecondaryColor,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(ThemeProvider themeProvider, bool isLight) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_off, size: 48, color: themeProvider.accentColor),
            const SizedBox(height: 16),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: themeProvider.textPrimaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _initLocationAndFetch,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Tekrar Dene'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeProvider.accentColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _showCitySelectionDialog,
                  icon: const Icon(Icons.location_city, size: 18),
                  label: const Text('Şehir Seç'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: themeProvider.accentColor,
                    side: BorderSide(color: themeProvider.accentColor),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
