# 🧭 UniNav — Campus Navigation & Smart Guide App
### Project Blueprint & Step-by-Step Development Guide

> **⚠️ AI MONITORING NOTICE**
> This project and its development workflow are being actively monitored by an **external AI agent** deployed by UniNav Solutions. The agent tracks commit history, code quality, milestone completion, and adherence to this guide. All progress must align with the phases defined below. Deviations or skipped steps will be flagged automatically.

---

## 📋 Table of Contents

1. [Project Overview](#1-project-overview)
2. [Problem Statement](#2-problem-statement)
3. [Tech Stack & Architecture](#3-tech-stack--architecture)
4. [GitHub Commit Strategy](#4-github-commit-strategy)
5. [Phase 1 — Project Initialization](#5-phase-1--project-initialization)
6. [Phase 2 — Maps Integration](#6-phase-2--maps-integration)
7. [Phase 3 — Navigation Logic](#7-phase-3--navigation-logic)
8. [Phase 4 — UI Enhancements](#8-phase-4--ui-enhancements)
9. [Advanced Features (Optional)](#9-advanced-features-optional)
10. [Offline Map Support](#10-offline-map-support)
11. [AI Agent Monitoring Protocol](#11-ai-agent-monitoring-protocol)
12. [Testing & QA Checklist](#12-testing--qa-checklist)
13. [Folder Structure](#13-folder-structure)
14. [Deployment & Submission](#14-deployment--submission)

---

## 1. Project Overview

**UniNav** is a Flutter-based smart campus navigation application designed for university students, faculty, and visitors. It solves the core problem of disorientation on large campuses by providing real-time indoor and outdoor navigation, voice-guided directions, AR overlays, and offline map support.

| Field            | Detail                                               |
|------------------|------------------------------------------------------|
| **Client**       | UniNav Solutions                                     |
| **Platform**     | Flutter (Android + iOS)                              |
| **Maps**         | Google Maps SDK + Indoor Mapping API                 |
| **Navigation**   | Step-by-step + Voice-guided + AR (optional)          |
| **Offline**      | Cached map tiles for limited-connectivity zones      |
| **Monitoring**   | External AI Agent (continuous integration tracking)  |

---

## 2. Problem Statement

| Pain Point                          | Impact                                      |
|-------------------------------------|---------------------------------------------|
| Difficulty locating classrooms/offices | Students late to class, frustrated visitors |
| Time wasted during initial campus days | Poor onboarding experience for new joiners  |
| No centralized navigation system    | Fragmented signage, outdated paper maps     |
| Poor accessibility for visitors     | Inability to self-navigate unfamiliar areas |

---

## 3. Tech Stack & Architecture

```
Flutter App
├── Frontend (Dart / Flutter Widgets)
│   ├── Google Maps Flutter Plugin
│   ├── AR Core / AR Kit (Optional)
│   └── Custom UI Components
├── Backend Services
│   ├── Firebase Firestore (location data)
│   ├── Firebase Auth (user login)
│   └── Google Maps Directions API
├── Mapping
│   ├── Google Maps SDK (outdoor)
│   ├── Indoor Atlas / Google Indoor Maps (indoor)
│   └── Tile caching for offline maps
└── Voice
    └── Flutter TTS (Text-to-Speech for directions)
```

---

## 4. GitHub Commit Strategy

> **Monitored by AI Agent** — Each phase must correspond to clearly labelled commits. The agent validates that commit messages follow the naming convention below.

### Commit Naming Convention

```
[PHASE] Short description of what was done
```

### Required Commit Phases (in order)

| # | Phase Tag        | Description                                      |
|---|------------------|--------------------------------------------------|
| 1 | `[INIT]`         | Project setup, dependencies, folder structure    |
| 2 | `[MAPS]`         | Google Maps + Indoor Mapping integration         |
| 3 | `[NAV]`          | Navigation logic, directions, route calculation  |
| 4 | `[UI]`           | UI polish, theming, accessibility enhancements   |
| 5 | `[FEAT]`         | Optional: AR navigation, voice guide, offline    |
| 6 | `[FIX]`          | Bug fixes across any phase                       |
| 7 | `[TEST]`         | Unit + integration tests                         |
| 8 | `[DOCS]`         | Documentation updates                            |

### Example Commit Log (Expected)
```bash
git commit -m "[INIT] Initialize Flutter project with base folder structure"
git commit -m "[INIT] Add pubspec.yaml dependencies for maps, TTS, and AR"
git commit -m "[MAPS] Integrate Google Maps Flutter plugin with API key setup"
git commit -m "[MAPS] Add indoor map layer for Building A and B"
git commit -m "[NAV] Implement route calculation using Directions API"
git commit -m "[NAV] Add step-by-step turn-by-turn instruction parser"
git commit -m "[UI] Design search bar with autocomplete for campus locations"
git commit -m "[UI] Add dark mode and accessibility font scaling"
```

---

## 5. Phase 1 — Project Initialization

> **🤖 AI Agent Checkpoint:** Validates that Flutter project is properly initialized, all required packages are declared, and environment variables are externalized.

### Step 1.1 — Create Flutter Project

```bash
flutter create uninav_app
cd uninav_app
```

### Step 1.2 — Configure `pubspec.yaml`

Add the following dependencies:

```yaml
dependencies:
  flutter:
    sdk: flutter
  google_maps_flutter: ^2.5.0
  flutter_tts: ^3.8.3
  geolocator: ^10.1.0
  permission_handler: ^11.0.1
  firebase_core: ^2.24.0
  cloud_firestore: ^4.14.0
  firebase_auth: ^4.16.0
  cached_network_image: ^3.3.0
  flutter_cache_manager: ^3.3.1
  ar_flutter_plugin: ^0.7.3       # Optional — AR feature
  lottie: ^2.7.0                  # For loading animations
  provider: ^6.1.1                # State management
  go_router: ^12.1.1              # App routing
  http: ^1.1.0
  dotenv: ^4.1.0                  # Secure API key management
```

### Step 1.3 — Firebase Setup

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase for the project
flutterfire configure
```

### Step 1.4 — Environment Variables

Create a `.env` file at the project root (add to `.gitignore`):

```env
GOOGLE_MAPS_API_KEY=your_api_key_here
FIREBASE_PROJECT_ID=your_project_id
```

> **⚠️ Never commit API keys.** The AI agent will flag any commit containing raw API keys in tracked files.

### Step 1.5 — Folder Structure Setup

```bash
mkdir -p lib/{screens,widgets,models,services,utils,providers,constants}
```

### ✅ Phase 1 Commit Checklist

- [ ] `[INIT]` Flutter project created
- [ ] `[INIT]` pubspec.yaml with all dependencies added
- [ ] `[INIT]` Firebase configured and `google-services.json` / `GoogleService-Info.plist` added
- [ ] `[INIT]` `.env` created and `.gitignore` updated
- [ ] `[INIT]` Base folder structure committed

---

## 6. Phase 2 — Maps Integration

> **🤖 AI Agent Checkpoint:** Validates that Google Maps renders correctly, current location is detected, indoor maps load for designated buildings, and location markers are placed accurately.

### Step 2.1 — Enable Google Maps on Android & iOS

**Android** — `android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="${GOOGLE_MAPS_API_KEY}"/>
```

**iOS** — `ios/Runner/AppDelegate.swift`:

```swift
GMSServices.provideAPIKey("YOUR_API_KEY")
```

### Step 2.2 — Basic Map Screen

```dart
// lib/screens/map_screen.dart
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const LatLng _campusCenter = LatLng(28.6139, 77.2090); // Replace with actual campus coords

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('UniNav Campus Map')),
      body: GoogleMap(
        initialCameraPosition: const CameraPosition(
          target: _campusCenter,
          zoom: 17.0,
        ),
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        indoorViewEnabled: true,       // Enables Google Indoor Maps
        mapToolbarEnabled: false,
      ),
    );
  }
}
```

### Step 2.3 — Location Permission Handling

```dart
// lib/services/location_service.dart
import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<Position?> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }
}
```

### Step 2.4 — Campus Location Markers (Firestore)

Store campus locations in Firestore under the collection `campus_locations`:

```json
{
  "id": "room_101",
  "name": "Room 101 — Computer Science",
  "building": "Block A",
  "floor": 1,
  "lat": 28.6142,
  "lng": 77.2093,
  "type": "classroom",
  "tags": ["CS", "lab", "ground floor"]
}
```

### ✅ Phase 2 Commit Checklist

- [ ] `[MAPS]` Google Maps plugin configured for Android + iOS
- [ ] `[MAPS]` Campus center coordinates set and map renders
- [ ] `[MAPS]` Location permissions implemented
- [ ] `[MAPS]` Indoor map view enabled
- [ ] `[MAPS]` Firestore location data model defined
- [ ] `[MAPS]` Campus markers loaded from Firestore and placed on map

---

## 7. Phase 3 — Navigation Logic

> **🤖 AI Agent Checkpoint:** Validates that route calculation functions correctly, directions are parsed and displayed step-by-step, and voice output triggers at each turn. Indoor floor transitions must be handled.

### Step 3.1 — Google Directions API Integration

```dart
// lib/services/directions_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class DirectionsService {
  final String _apiKey = const String.fromEnvironment('MAPS_API_KEY');

  Future<Map<String, dynamic>?> getDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/directions/json'
      '?origin=$originLat,$originLng'
      '&destination=$destLat,$destLng'
      '&mode=walking'
      '&key=$_apiKey',
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    return null;
  }
}
```

### Step 3.2 — Step-by-Step Instruction Model

```dart
// lib/models/nav_step.dart
class NavStep {
  final String instruction;   // HTML instruction text
  final String distance;      // e.g., "50 m"
  final String duration;      // e.g., "1 min"
  final double endLat;
  final double endLng;

  NavStep({
    required this.instruction,
    required this.distance,
    required this.duration,
    required this.endLat,
    required this.endLng,
  });

  factory NavStep.fromJson(Map<String, dynamic> json) {
    return NavStep(
      instruction: json['html_instructions'],
      distance: json['distance']['text'],
      duration: json['duration']['text'],
      endLat: json['end_location']['lat'],
      endLng: json['end_location']['lng'],
    );
  }
}
```

### Step 3.3 — Voice-Guided Directions

```dart
// lib/services/voice_service.dart
import 'package:flutter_tts/flutter_tts.dart';

class VoiceService {
  final FlutterTts _tts = FlutterTts();

  VoiceService() {
    _tts.setLanguage("en-US");
    _tts.setSpeechRate(0.5);
    _tts.setVolume(1.0);
  }

  Future<void> speak(String text) async {
    // Strip HTML tags from direction instructions
    final clean = text.replaceAll(RegExp(r'<[^>]*>'), '');
    await _tts.speak(clean);
  }

  Future<void> stop() async => await _tts.stop();
}
```

### Step 3.4 — Route Polyline on Map

```dart
// In MapScreen — draw the route as a polyline
Set<Polyline> _buildPolylines(List<LatLng> points) {
  return {
    Polyline(
      polylineId: const PolylineId('route'),
      points: points,
      color: const Color(0xFF1A73E8),
      width: 5,
    ),
  };
}
```

### Step 3.5 — Indoor Floor Navigation Logic

```dart
// lib/services/indoor_navigation_service.dart
class IndoorNavigationService {
  /// Returns floor-by-floor path instructions
  List<String> getIndoorPath({
    required String building,
    required int startFloor,
    required int endFloor,
    required String destinationRoom,
  }) {
    List<String> steps = [];

    if (startFloor != endFloor) {
      int diff = endFloor - startFloor;
      String via = diff.abs() <= 2 ? 'stairs' : 'elevator';
      String direction = diff > 0 ? 'up' : 'down';
      steps.add('Take the $via $direction to Floor $endFloor in $building');
    }

    steps.add('Head towards $destinationRoom');
    steps.add('Your destination is on your ${endFloor > 0 ? "left" : "right"}');
    return steps;
  }
}
```

### ✅ Phase 3 Commit Checklist

- [ ] `[NAV]` Directions API service created and tested
- [ ] `[NAV]` NavStep model parses API response correctly
- [ ] `[NAV]` Route polyline draws on map
- [ ] `[NAV]` Step-by-step panel shows current instruction
- [ ] `[NAV]` Voice service speaks each instruction aloud
- [ ] `[NAV]` Indoor floor transition logic implemented
- [ ] `[NAV]` ETA and distance shown in real time

---

## 8. Phase 4 — UI Enhancements

> **🤖 AI Agent Checkpoint:** Validates that search is functional with autocomplete, the UI is responsive across screen sizes, dark mode works, and accessibility standards (font scaling, contrast ratios) are met.

### Step 4.1 — Location Search Bar with Autocomplete

```dart
// lib/widgets/search_bar_widget.dart
import 'package:flutter/material.dart';

class CampusSearchBar extends StatelessWidget {
  final Function(String) onSearch;

  const CampusSearchBar({super.key, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: SearchBar(
        hintText: 'Search classrooms, offices, facilities...',
        leading: const Icon(Icons.search),
        onChanged: onSearch,
        elevation: const MaterialStatePropertyAll(4),
      ),
    );
  }
}
```

### Step 4.2 — Navigation Bottom Sheet

Display step-by-step instructions in a draggable bottom sheet:

```dart
DraggableScrollableSheet(
  initialChildSize: 0.3,
  minChildSize: 0.1,
  maxChildSize: 0.6,
  builder: (context, controller) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black26)],
      ),
      child: ListView.builder(
        controller: controller,
        itemCount: steps.length,
        itemBuilder: (context, index) => ListTile(
          leading: const Icon(Icons.turn_right, color: Color(0xFF1A73E8)),
          title: Text(steps[index].instruction),
          subtitle: Text('${steps[index].distance} · ${steps[index].duration}'),
        ),
      ),
    );
  },
)
```

### Step 4.3 — App Theme

```dart
// lib/constants/theme.dart
import 'package:flutter/material.dart';

final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  colorSchemeSeed: const Color(0xFF1A73E8),
  brightness: Brightness.light,
  fontFamily: 'Inter',
);

final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  colorSchemeSeed: const Color(0xFF1A73E8),
  brightness: Brightness.dark,
  fontFamily: 'Inter',
);
```

### Step 4.4 — Splash Screen & Onboarding

- Design a 3-screen onboarding flow for first-time users
- Screen 1: "Find any classroom instantly"
- Screen 2: "Voice-guided step-by-step directions"
- Screen 3: "Works offline across campus"

### ✅ Phase 4 Commit Checklist

- [ ] `[UI]` Search bar with campus location autocomplete
- [ ] `[UI]` Bottom sheet navigation panel
- [ ] `[UI]` Light and dark theme configured
- [ ] `[UI]` Splash screen + onboarding flow
- [ ] `[UI]` Responsive layout for tablet and mobile
- [ ] `[UI]` Accessibility: font scaling, contrast ratios, screen reader labels
- [ ] `[UI]` Map markers with custom icons per location type

---

## 9. Advanced Features (Optional)

### AR Navigation

Uses the device camera to overlay directional arrows in the real world.

```dart
// lib/screens/ar_navigation_screen.dart
// Uses ar_flutter_plugin
// Anchor AR nodes at campus GPS waypoints
// Display floating arrows and distance labels
// Trigger voice instructions on proximity
```

**Implementation Steps:**
1. Initialize AR session on screen open
2. Convert GPS waypoints to AR world anchors
3. Place 3D directional arrow models at each anchor
4. Update arrow directions based on device heading (compass)
5. Show distance countdown as user approaches each anchor

> **Note:** AR requires physical device testing. Simulator support is limited.

---

## 10. Offline Map Support

### Strategy: Tile Caching

```dart
// lib/services/offline_map_service.dart
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class OfflineMapService {
  static const String _cacheKey = 'campus_map_tiles';

  Future<void> preCacheCampusTiles(List<String> tileUrls) async {
    final cacheManager = CacheManager(Config(_cacheKey));
    for (final url in tileUrls) {
      await cacheManager.downloadFile(url);
    }
  }
}
```

**Offline Support Checklist:**
- [ ] Campus boundary tile URLs identified and pre-fetched on first app launch
- [ ] Indoor map floor plan images cached as local assets
- [ ] Firestore offline persistence enabled (`Settings(persistenceEnabled: true)`)
- [ ] Navigation instructions cached for frequently visited routes
- [ ] "You are offline" banner shown with graceful degradation

---

## 11. AI Agent Monitoring Protocol

> This section defines how the external AI agent oversees this project.

### What the Agent Monitors

| Category              | How It's Tracked                                         |
|-----------------------|----------------------------------------------------------|
| **Commit Quality**    | Validates message format and phase progression order     |
| **API Key Safety**    | Scans diffs for hardcoded secrets                        |
| **Phase Completion**  | Checks that all checklist items per phase are committed  |
| **Code Structure**    | Validates folder structure matches the spec              |
| **Test Coverage**     | Flags phases without corresponding test files            |
| **Build Health**      | Monitors CI/CD pipeline for failing builds               |

### Agent Integration Points

```
GitHub Repository
    └── .github/
        └── workflows/
            └── uninav_agent_monitor.yml   ← AI agent CI hook
```

The agent runs on every push and pull request. It will:
- ✅ **Approve** commits that follow the naming convention and include required changes
- ⚠️ **Warn** on commits that skip checklist items or lack tests
- ❌ **Block merges** if API keys are detected in tracked files

### Reporting

The agent generates a progress report after each phase is completed and posts it as a PR comment with:
- Phase completion percentage
- Outstanding checklist items
- Flagged issues (if any)
- Recommendation for next steps

---

## 12. Testing & QA Checklist

### Unit Tests

```bash
flutter test test/unit/
```

| Test File                     | Covers                            |
|-------------------------------|-----------------------------------|
| `directions_service_test.dart` | API response parsing              |
| `indoor_navigation_test.dart`  | Floor transition logic            |
| `location_service_test.dart`   | Permission handling               |
| `voice_service_test.dart`      | TTS speech trigger                |

### Integration Tests

```bash
flutter test integration_test/
```

| Test File                        | Covers                               |
|----------------------------------|--------------------------------------|
| `map_render_test.dart`           | Map loads within 3 seconds           |
| `search_autocomplete_test.dart`  | Search returns correct results       |
| `navigation_flow_test.dart`      | Full nav flow: search → route → walk |

### Manual QA

- [ ] Test on Android (API 26+) and iOS (14+)
- [ ] Test offline mode by enabling airplane mode after loading
- [ ] Verify voice directions trigger correctly at each step
- [ ] Validate indoor floor switching for multi-floor buildings
- [ ] Check accessibility with TalkBack (Android) and VoiceOver (iOS)

---

## 13. Folder Structure

```
uninav_app/
├── lib/
│   ├── main.dart
│   ├── constants/
│   │   ├── theme.dart
│   │   └── campus_locations.dart
│   ├── models/
│   │   ├── campus_location.dart
│   │   └── nav_step.dart
│   ├── providers/
│   │   ├── map_provider.dart
│   │   └── navigation_provider.dart
│   ├── screens/
│   │   ├── splash_screen.dart
│   │   ├── onboarding_screen.dart
│   │   ├── map_screen.dart
│   │   ├── search_screen.dart
│   │   ├── navigation_screen.dart
│   │   └── ar_navigation_screen.dart
│   ├── services/
│   │   ├── location_service.dart
│   │   ├── directions_service.dart
│   │   ├── indoor_navigation_service.dart
│   │   ├── voice_service.dart
│   │   └── offline_map_service.dart
│   ├── utils/
│   │   ├── html_parser.dart
│   │   └── polyline_decoder.dart
│   └── widgets/
│       ├── search_bar_widget.dart
│       ├── nav_step_tile.dart
│       ├── location_marker.dart
│       └── floor_selector.dart
├── test/
│   └── unit/
├── integration_test/
├── assets/
│   ├── fonts/
│   ├── images/
│   └── maps/           ← Cached floor plan images
├── .env                ← Gitignored
├── .gitignore
├── pubspec.yaml
└── README.md
```

---

## 14. Deployment & Submission

### Build Commands

```bash
# Android
flutter build apk --release

# iOS
flutter build ipa --release
```

### Final Submission Checklist

- [ ] All 4 phase commits present and correctly tagged
- [ ] README.md updated with setup instructions and screenshots
- [ ] `.env.example` added (with placeholder values, not real keys)
- [ ] All tests passing (`flutter test`)
- [ ] APK/IPA successfully builds without errors
- [ ] AI agent reports no flagged issues on final commit
- [ ] GitHub repository is set to the correct visibility (public/private per submission spec)

---

> **📌 Reminder:** This document is the single source of truth for the UniNav project. The external AI agent references it to validate milestone completion. Do not modify phase definitions without team lead approval, as changes will be detected and flagged by the monitoring system.

---

*Document Version: 1.0 | Project: UniNav Campus Navigation App | Client: UniNav Solutions*