class NavStep {
  final String instruction;
  final String distance;
  final String duration;
  final double endLat;
  final double endLng;

  NavStep({
    required this.instruction,
    required this.distance,
    required this.duration,
    required this.endLat,
    required this.endLng,
  });

  factory NavStep.fromDirectionsStep(Map<String, dynamic> json) {
    final end = json['end_location'] as Map<String, dynamic>;
    return NavStep(
      instruction: json['html_instructions'] as String? ?? '',
      distance: (json['distance'] as Map<String, dynamic>)['text'] as String? ?? '',
      duration: (json['duration'] as Map<String, dynamic>)['text'] as String? ?? '',
      endLat: (end['lat'] as num).toDouble(),
      endLng: (end['lng'] as num).toDouble(),
    );
  }
}
