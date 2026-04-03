class IndoorNavigationService {
  List<String> getIndoorPath({
    required String building,
    required int startFloor,
    required int endFloor,
    required String destinationRoom,
  }) {
    final steps = <String>[];

    if (startFloor != endFloor) {
      final diff = endFloor - startFloor;
      final via = diff.abs() <= 2 ? 'stairs' : 'elevator';
      final direction = diff > 0 ? 'up' : 'down';
      steps.add('Take the $via $direction to Floor $endFloor in $building');
    }

    steps.add('Head towards $destinationRoom');
    steps.add('Your destination is on your ${endFloor > 0 ? "left" : "right"}');
    return steps;
  }
}
