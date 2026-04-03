import 'package:flutter/foundation.dart';

import '../models/nav_step.dart';

/// Reserved for active route, step index, and TTS coordination (Phase 3–4).
class NavigationProvider extends ChangeNotifier {
  List<NavStep> steps = [];

  void setSteps(List<NavStep> value) {
    steps = value;
    notifyListeners();
  }
}
