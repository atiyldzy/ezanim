import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../models/mosque_model.dart';

class MosqueService {
  static final MosqueService _instance = MosqueService._internal();
  factory MosqueService() => _instance;
  MosqueService._internal();

  final List<String> _overpassMirrors = [
    'https://overpass.kumi.systems/api/interpreter',
    'https://lz4.overpass-api.de/api/interpreter',
    'https://overpass-api.de/api/interpreter',
    'https://maps.mail.ru/osm/tools/overpass/api/interpreter',
  ];

  /// Fetch mosques around any coordinates in Turkey (city center or district)
  Future<List<MosqueModel>> fetchNearbyMosques({
    required double lat,
    required double lon,
    double radiusKm = 5.0,
    String? cityHint,
    String? districtHint,
  }) async {
    List<MosqueModel> mosques = [];

    // 1. Try Nominatim Bounded Search (Fastest & most reliable across Turkey)
    try {
      mosques = await _fetchFromNominatim(lat, lon, radiusKm);
    } catch (e) {
      debugPrint('Nominatim API error: $e');
    }

    // If few or no mosques found in initial radius, expand radius automatically
    if (mosques.length < 3 && radiusKm < 15.0) {
      try {
        debugPrint('Expanding search radius to 15km for better district coverage...');
        final expanded = await _fetchFromNominatim(lat, lon, 15.0);
        if (expanded.isNotEmpty) {
          mosques = _mergeMosques(mosques, expanded);
        }
      } catch (e) {
        debugPrint('Expanded Nominatim error: $e');
      }
    }

    // 2. If still empty, try Overpass API mirrors
    if (mosques.isEmpty) {
      for (final mirror in _overpassMirrors) {
        try {
          final overpassResults = await _fetchFromOverpass(mirror, lat, lon, radiusKm.clamp(5.0, 20.0));
          if (overpassResults.isNotEmpty) {
            mosques = overpassResults;
            break;
          }
        } catch (e) {
          debugPrint('Overpass mirror $mirror failed: $e');
        }
      }
    }

    // 3. Fallback: Search by City / District name if provided
    if (mosques.isEmpty && (cityHint != null || districtHint != null)) {
      try {
        final query = 'cami ${districtHint ?? ''} ${cityHint ?? ''}'.trim();
        debugPrint('Fallback search by location name: $query');
        mosques = await searchMosquesByQuery(query, userLat: lat, userLon: lon);
      } catch (e) {
        debugPrint('Fallback text search error: $e');
      }
    }

    // Sort by distance (closest first)
    mosques.sort((a, b) => a.distance.compareTo(b.distance));

    return mosques;
  }

  /// Nominatim Bounded Search with viewbox
  Future<List<MosqueModel>> _fetchFromNominatim(double lat, double lon, double radiusKm) async {
    final double deltaLat = radiusKm / 111.0;
    final double deltaLon = radiusKm / (111.0 * cos(lat * pi / 180.0));

    final double minLon = lon - deltaLon;
    final double maxLon = lon + deltaLon;
    final double minLat = lat - deltaLat;
    final double maxLat = lat + deltaLat;

    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/search?'
      'q=cami&format=json&viewbox=$minLon,$maxLat,$maxLon,$minLat'
      '&bounded=1&limit=50&addressdetails=1',
    );

    final response = await http.get(
      uri,
      headers: {
        'User-Agent': 'EzanimApp/1.0 (contact@ezanim.app)',
        'Accept-Language': 'tr,en;q=0.9',
      },
    ).timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw Exception('Nominatim returned status ${response.statusCode}');
    }

    final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
    final List<MosqueModel> results = [];

    for (var item in data) {
      if (item is! Map<String, dynamic>) continue;

      final double? mLat = double.tryParse(item['lat']?.toString() ?? '');
      final double? mLon = double.tryParse(item['lon']?.toString() ?? '');
      if (mLat == null || mLon == null) continue;

      final String name = (item['name'] ?? '').toString();
      final String displayName = (item['display_name'] ?? '').toString().toLowerCase();

      // Filter non-mosque places of worship (churches, synagogues)
      if (_isNonMosque(name) || _isNonMosque(displayName)) {
        continue;
      }

      final double distance = Geolocator.distanceBetween(lat, lon, mLat, mLon);
      results.add(MosqueModel.fromNominatim(item, lat, lon, distance));
    }

    return _filterDuplicates(results);
  }

  /// Overpass API query with multiple mirrors
  Future<List<MosqueModel>> _fetchFromOverpass(String endpoint, double lat, double lon, double radiusKm) async {
    final int radiusMeters = (radiusKm * 1000).toInt();
    final String query = '''
[out:json][timeout:10];
(
  node["amenity"="place_of_worship"](around:$radiusMeters,$lat,$lon);
  way["amenity"="place_of_worship"](around:$radiusMeters,$lat,$lon);
  node["building"="mosque"](around:$radiusMeters,$lat,$lon);
  way["building"="mosque"](around:$radiusMeters,$lat,$lon);
);
out center 40;
''';

    final uri = Uri.parse(endpoint);
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'User-Agent': 'EzanimApp/1.0 (contact@ezanim.app)',
      },
      body: 'data=${Uri.encodeComponent(query)}',
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Overpass mirror error: ${response.statusCode}');
    }

    final data = json.decode(utf8.decode(response.bodyBytes));
    final elements = data['elements'] as List? ?? [];
    final List<MosqueModel> results = [];

    for (var el in elements) {
      if (el is! Map<String, dynamic>) continue;
      final tags = el['tags'] as Map<String, dynamic>? ?? {};

      // Religion check if available
      final religion = tags['religion']?.toString().toLowerCase() ?? '';
      if (religion.isNotEmpty && religion != 'muslim') {
        continue;
      }

      final String name = tags['name']?.toString() ?? '';
      if (_isNonMosque(name)) continue;

      double? mLat = el['lat']?.toDouble();
      double? mLon = el['lon']?.toDouble();
      if (mLat == null || mLon == null) {
        if (el['center'] != null) {
          mLat = el['center']['lat']?.toDouble();
          mLon = el['center']['lon']?.toDouble();
        }
      }
      if (mLat == null || mLon == null) continue;

      final double distance = Geolocator.distanceBetween(lat, lon, mLat, mLon);
      results.add(MosqueModel.fromOverpass(el, lat, lon, distance));
    }

    return _filterDuplicates(results);
  }

  /// Search mosques by text query (e.g. "cami Yozgat", "cami Sivas Merkez", "cami Sorgun")
  Future<List<MosqueModel>> searchMosquesByQuery(String query, {double? userLat, double? userLon}) async {
    final searchTerms = query.toLowerCase().contains('cami') ? query : 'cami $query';
    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/search?'
      'q=${Uri.encodeComponent(searchTerms)}&countrycodes=tr&format=json&limit=30&addressdetails=1',
    );

    final response = await http.get(
      uri,
      headers: {
        'User-Agent': 'EzanimApp/1.0 (contact@ezanim.app)',
        'Accept-Language': 'tr,en;q=0.9',
      },
    ).timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) return [];

    final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
    final List<MosqueModel> results = [];

    for (var item in data) {
      if (item is! Map<String, dynamic>) continue;

      final double? mLat = double.tryParse(item['lat']?.toString() ?? '');
      final double? mLon = double.tryParse(item['lon']?.toString() ?? '');
      if (mLat == null || mLon == null) continue;

      final String name = (item['name'] ?? '').toString();
      final String displayName = (item['display_name'] ?? '').toString().toLowerCase();

      if (_isNonMosque(name) || _isNonMosque(displayName)) continue;

      double distance = 0.0;
      if (userLat != null && userLon != null) {
        distance = Geolocator.distanceBetween(userLat, userLon, mLat, mLon);
      }

      results.add(MosqueModel.fromNominatim(item, userLat ?? mLat, userLon ?? mLon, distance));
    }

    return _filterDuplicates(results);
  }

  bool _isNonMosque(String text) {
    final lower = text.toLowerCase();
    return lower.contains('kilise') ||
        lower.contains('church') ||
        lower.contains('katedral') ||
        lower.contains('cathedral') ||
        lower.contains('sinagog') ||
        lower.contains('synagogue') ||
        lower.contains('havra');
  }

  List<MosqueModel> _filterDuplicates(List<MosqueModel> items) {
    final List<MosqueModel> unique = [];
    for (var item in items) {
      final isDuplicate = unique.any((existing) {
        final dist = Geolocator.distanceBetween(existing.lat, existing.lon, item.lat, item.lon);
        return dist < 35.0 || (existing.name == item.name && dist < 150.0);
      });
      if (!isDuplicate) {
        unique.add(item);
      }
    }
    return unique;
  }

  List<MosqueModel> _mergeMosques(List<MosqueModel> list1, List<MosqueModel> list2) {
    final combined = [...list1, ...list2];
    return _filterDuplicates(combined);
  }
}
