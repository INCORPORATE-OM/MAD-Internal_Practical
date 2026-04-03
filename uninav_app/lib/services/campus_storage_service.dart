import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/campus_locations.dart';
import '../models/campus_location.dart';

/// Persists campus POIs on-device (no cloud). Uses [SharedPreferences] JSON.
class CampusStorageService {
  CampusStorageService._();
  static final CampusStorageService instance = CampusStorageService._();

  static const _prefsKey = 'uninav_campus_locations_v1';

  /// Loads saved locations, or seeds from [kCampusLocationJson] once and saves.
  Future<List<CampusLocation>> loadLocations() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null || raw.isEmpty) {
      final seed =
          kCampusLocationJson.map(CampusLocation.fromJson).toList();
      await saveLocations(seed);
      return seed;
    }
    final decoded = json.decode(raw) as List<dynamic>;
    return decoded
        .map((e) => CampusLocation.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveLocations(List<CampusLocation> locations) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded =
        json.encode(locations.map((e) => e.toJson()).toList());
    await prefs.setString(_prefsKey, encoded);
  }
}
