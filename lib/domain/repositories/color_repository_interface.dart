import 'package:flutter/foundation.dart';

import '../entities/color_entity.dart';

abstract class ColorRepositoryInterface extends Listenable {
  // All colors in the database (both locked and unlocked).
  List<ColorEntity> get allColors;

  // Initialise the repository, loading persisted data.
  Future<void> init();

  // Persist the current state to storage.
  Future<void> save();

  // Mark a color as unlocked and associate it with the photo at [imagePath].
  Future<void> unlockColor(String id, String imagePath);
}
