/// Default seed data used on first launch (copied into local storage).
/// To update persisted POIs, use `CampusStorageService.instance.saveLocations`.
const List<Map<String, dynamic>> kCampusLocationJson = [
  {
    'id': 'room_101',
    'name': 'Room 101 — Computer Science',
    'building': 'Block A',
    'floor': 1,
    'lat': 28.6142,
    'lng': 77.2093,
    'type': 'classroom',
    'tags': ['CS', 'lab', 'ground floor'],
  },
  {
    'id': 'library_main',
    'name': 'Central Library',
    'building': 'Block B',
    'floor': 2,
    'lat': 28.6140,
    'lng': 77.2088,
    'type': 'facility',
    'tags': ['study', 'books'],
  },
];
