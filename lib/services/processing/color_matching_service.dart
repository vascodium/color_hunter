import 'dart:math';
import 'package:flutter/material.dart';

import '../../core/extensions/color_extensions.dart';
import '../../domain/entities/color_entity.dart';

// Matches extracted colors against the locked color catalog
// using Euclidean distance in RGB space.
class ColorMatchingService {
  static const double matchThreshold = 45.0;

  // Returns which locked colors are close enough to the extracted colors.
  List<ColorEntity> findMatches({
    required List<Color> extractedColors,
    required List<ColorEntity> lockedColors,
  }) {
    final newlyUnlocked = <ColorEntity>[];
    final matchedIds = <String>{};

    for (final extractedColor in extractedColors) {
      ColorEntity? closestColor;
      double minDistance = double.maxFinite;

      for (final lockedColor in lockedColors) {
        if (matchedIds.contains(lockedColor.id)) continue;

        final targetColor = lockedColor.flutterColor;

        final rDiff = extractedColor.redVal - targetColor.redVal;
        final gDiff = extractedColor.greenVal - targetColor.greenVal;
        final bDiff = extractedColor.blueVal - targetColor.blueVal;
        final distance = sqrt(rDiff * rDiff + gDiff * gDiff + bDiff * bDiff);

        if (distance < minDistance) {
          minDistance = distance;
          closestColor = lockedColor;
        }
      }

      if (closestColor != null && minDistance < matchThreshold) {
        matchedIds.add(closestColor.id);
        newlyUnlocked.add(closestColor);
      }
    }

    return newlyUnlocked;
  }
}
