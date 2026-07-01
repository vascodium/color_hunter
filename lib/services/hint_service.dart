import 'dart:math';

import '../core/constants/app_strings.dart';
import '../domain/entities/color_entity.dart';

// Provides randomised color hints from the locked collection.
class HintService {
  // Returns a hint for a random locked color.
  String getRandomHint(List<ColorEntity> lockedColors) {
    if (lockedColors.isEmpty) {
      return AppStrings.allColorsUnlockedHint;
    }
    final random = Random();
    final randomColor = lockedColors[random.nextInt(lockedColors.length)];
    return '${AppStrings.hintPrefix}${randomColor.hint}';
  }
}
