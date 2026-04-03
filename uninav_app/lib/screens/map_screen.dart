import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/campus_location.dart';
import '../models/nav_step.dart';
import '../services/campus_storage_service.dart';
import '../services/directions_service.dart';
import '../services/location_service.dart';
import '../services/voice_service.dart';
import '../utils/html_parser.dart';
import '../widgets/search_bar_widget.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static final LatLng _campusCenter = LatLng(28.6139, 77.2090);

  final _mapController = MapController();
  List<CampusLocation> _locations = [];
  final _locationService = LocationService();
  final _directions = DirectionsService();
  final _voice = VoiceService();

  List<CampusLocation> _filtered = [];
  String _query = '';
  List<NavStep> _steps = [];
  List<LatLng> _routePoints = [];
  List<Marker> _markers = [];
  bool _loadingRoute = false;
  bool _loadingCampus = true;
  CampusLocation? _destination;
  LatLng? _userPoint;

  @override
  void initState() {
    super.initState();
    _loadCampusData();
    _refreshUserLocation();
  }

  Future<void> _loadCampusData() async {
    final list = await CampusStorageService.instance.loadLocations();
    if (!mounted) return;
    setState(() {
      _locations = list;
      _filtered = List.of(_locations);
      _loadingCampus = false;
      _syncMarkers();
    });
  }

  Future<void> _refreshUserLocation() async {
    final pos = await _locationService.getCurrentPosition();
    if (!mounted) return;
    if (pos != null) {
      setState(() {
        _userPoint = LatLng(pos.latitude, pos.longitude);
        _syncMarkers();
      });
    }
  }

  void _syncMarkers() {
    final campusMarkers = <Marker>[
      for (final loc in _filtered)
        Marker(
          point: LatLng(loc.lat, loc.lng),
          width: 44,
          height: 44,
          alignment: Alignment.bottomCenter,
          child: GestureDetector(
            onTap: () => _navigateTo(loc),
            child: Tooltip(
              message: loc.name,
              child: const Icon(
                Icons.place,
                color: Color(0xFF1A73E8),
                size: 40,
              ),
            ),
          ),
        ),
    ];

    if (_userPoint != null) {
      campusMarkers.add(
        Marker(
          point: _userPoint!,
          width: 28,
          height: 28,
          child: const Icon(
            Icons.my_location,
            color: Color(0xFF00897B),
            size: 28,
          ),
        ),
      );
    }

    _markers = campusMarkers;
  }

  void _onSearch(String q) {
    setState(() {
      _query = q.trim().toLowerCase();
      _filtered = _locations.where((l) {
        if (_query.isEmpty) return true;
        final blob =
            '${l.name} ${l.building} ${l.type} ${l.tags.join(' ')}'.toLowerCase();
        return blob.contains(_query);
      }).toList();
      _syncMarkers();
    });
  }

  void _fitRoute(List<LatLng> points) {
    if (points.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (points.length >= 2) {
        _mapController.fitCamera(
          CameraFit.coordinates(
            coordinates: points,
            padding: const EdgeInsets.all(48),
            maxZoom: 18,
          ),
        );
      } else {
        _mapController.move(points.first, 17);
      }
    });
  }

  Future<void> _navigateTo(CampusLocation dest) async {
    setState(() {
      _destination = dest;
      _loadingRoute = true;
      _steps = [];
      _routePoints = [];
    });

    final pos = await _locationService.getCurrentPosition();
    final oLat = pos?.latitude ?? _campusCenter.latitude;
    final oLng = pos?.longitude ?? _campusCenter.longitude;

    final result = await _directions.getDirections(
      originLat: oLat,
      originLng: oLng,
      destLat: dest.lat,
      destLng: dest.lng,
    );

    if (!mounted) return;

    if (result == null) {
      setState(() => _loadingRoute = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not load directions. Add MAPS_API_KEY to .env (Directions API) or use --dart-define=MAPS_API_KEY=...',
          ),
        ),
      );
      return;
    }

    setState(() {
      _steps = result.steps;
      _loadingRoute = false;
      _routePoints = result.polylinePoints;
    });

    if (result.polylinePoints.isNotEmpty) {
      _fitRoute(result.polylinePoints);
    } else {
      _fitRoute([LatLng(oLat, oLng), LatLng(dest.lat, dest.lng)]);
    }

    if (_steps.isNotEmpty) {
      await _voice.speak(_steps.first.instruction);
    }
  }

  @override
  void dispose() {
    _voice.stop();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('UniNav Campus Map'),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _campusCenter,
              initialZoom: 17,
              minZoom: 3,
              maxZoom: 22,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.uninav.solutions.uninav_app',
              ),
              if (_routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _routePoints,
                      strokeWidth: 5,
                      color: const Color(0xFF1A73E8),
                    ),
                  ],
                ),
              MarkerLayer(markers: _markers),
              const SimpleAttributionWidget(
                source: Text('OpenStreetMap contributors'),
                alignment: Alignment.bottomRight,
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Material(
              color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.92),
              elevation: 2,
              child: CampusSearchBar(onSearch: _onSearch),
            ),
          ),
          if (_loadingRoute)
            const Center(child: CircularProgressIndicator()),
          if (_loadingCampus)
            Positioned.fill(
              child: AbsorbPointer(
                child: ColoredBox(
                  color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.65),
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
            ),
          Positioned(
            right: 16,
            bottom: _steps.isNotEmpty ? 200 : 88,
            child: Material(
              elevation: 4,
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: 'Center on my location',
                onPressed: () async {
                  await _refreshUserLocation();
                  if (_userPoint != null && mounted) {
                    _mapController.move(_userPoint!, 17);
                  }
                },
                icon: const Icon(Icons.my_location),
              ),
            ),
          ),
          if (_steps.isNotEmpty)
            Positioned.fill(
              child: DraggableScrollableSheet(
                initialChildSize: 0.3,
                minChildSize: 0.1,
                maxChildSize: 0.6,
                builder: (context, controller) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      boxShadow: const [
                        BoxShadow(blurRadius: 10, color: Colors.black26),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            _destination?.name ?? 'Route',
                            style: Theme.of(context).textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            controller: controller,
                            itemCount: _steps.length,
                            itemBuilder: (context, index) {
                              final step = _steps[index];
                              return ListTile(
                                leading: const Icon(Icons.turn_right, color: Color(0xFF1A73E8)),
                                title: Text(stripHtmlTags(step.instruction)),
                                subtitle: Text('${step.distance} · ${step.duration}'),
                                onTap: () => _voice.speak(step.instruction),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
      floatingActionButton: _filtered.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showDestinations(context),
              icon: const Icon(Icons.navigation),
              label: const Text('Destinations'),
            ),
    );
  }

  void _showDestinations(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: ListView.builder(
            itemCount: _filtered.length,
            itemBuilder: (context, i) {
              final loc = _filtered[i];
              return ListTile(
                title: Text(loc.name),
                subtitle: Text('${loc.building} · Floor ${loc.floor}'),
                onTap: () {
                  Navigator.pop(context);
                  _navigateTo(loc);
                },
              );
            },
          ),
        );
      },
    );
  }
}
