import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../models/nav_step.dart';
import '../utils/polyline_decoder.dart';

class DirectionsResult {
  DirectionsResult({required this.steps, required this.polylinePoints});

  final List<NavStep> steps;
  final List<LatLng> polylinePoints;
}

class DirectionsService {
  String get _apiKey =>
      dotenv.env['MAPS_API_KEY']?.trim() ??
      const String.fromEnvironment('MAPS_API_KEY', defaultValue: '');

  Future<DirectionsResult?> getDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    final key = _apiKey;
    if (key.isEmpty) return null;

    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/directions/json'
      '?origin=$originLat,$originLng'
      '&destination=$destLat,$destLng'
      '&mode=walking'
      '&key=$key',
    );

    final response = await http.get(url);
    if (response.statusCode != 200) return null;

    final data = json.decode(response.body) as Map<String, dynamic>;
    final routes = data['routes'] as List<dynamic>?;
    if (routes == null || routes.isEmpty) return null;

    final route = routes.first as Map<String, dynamic>;
    final overview = route['overview_polyline'] as Map<String, dynamic>?;
    final encoded = overview?['points'] as String? ?? '';
    final polylinePoints =
        encoded.isEmpty ? <LatLng>[] : decodeEncodedPolyline(encoded);

    final legs = route['legs'] as List<dynamic>? ?? [];
    final steps = <NavStep>[];
    for (final leg in legs) {
      final legSteps = (leg as Map<String, dynamic>)['steps'] as List<dynamic>? ?? [];
      for (final s in legSteps) {
        steps.add(NavStep.fromDirectionsStep(s as Map<String, dynamic>));
      }
    }

    return DirectionsResult(steps: steps, polylinePoints: polylinePoints);
  }
}
