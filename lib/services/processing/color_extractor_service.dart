import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

// Extracts dominant colours from an image file in a background isolate via [compute]
class ColorExtractorService {
  // Reads [file] and returns the [maxColors] most-frequent pixel
  // colours as ARGB integer values, sorted by frequency descending.
  Future<List<int>> extractDominantColors(File file, {int maxColors = 4}) async {
    final bytes = await file.readAsBytes();
    return compute(_extractColorsTask, _ExtractionConfig(bytes, maxColors));
  }

  // Worker entry point for isolate-based extraction.
  static List<int> _extractColorsTask(_ExtractionConfig config) {
    final image = img.decodeImage(config.imageBytes);
    if (image == null) return [];

    // The image is down-scaled to 50 px wide before sampling.
    final resized = img.copyResize(image, width: 50);
    final colorCounts = <int, int>{};

    for (var pixel in resized) {
      final r = pixel.r.toInt();
      final g = pixel.g.toInt();
      final b = pixel.b.toInt();
      final colorInt = (0xFF << 24) | ((r & 0xFF) << 16) | ((g & 0xFF) << 8) | (b & 0xFF);
      colorCounts[colorInt] = (colorCounts[colorInt] ?? 0) + 1;
    }

    final sortedColors = colorCounts.keys.toList()
      ..sort((a, b) => colorCounts[b]!.compareTo(colorCounts[a]!));

    final distinctColors = <int>[];
    const distanceThreshold = 60.0;

    for (final colorInt in sortedColors) {
      if (distinctColors.length >= config.maxColors) break;

      bool isDistinct = true;
      for (final selectedColor in distinctColors) {
        if (_colorDistance(colorInt, selectedColor) < distanceThreshold) {
          isDistinct = false;
          break;
        }
      }

      if (isDistinct) {
        distinctColors.add(colorInt);
      }
    }

    return distinctColors;
  }

  // Calculates the "Redmean" perceptual distance between two ARGB colors.
  static double _colorDistance(int c1, int c2) {
    final r1 = (c1 >> 16) & 0xFF;
    final g1 = (c1 >> 8) & 0xFF;
    final b1 = c1 & 0xFF;

    final r2 = (c2 >> 16) & 0xFF;
    final g2 = (c2 >> 8) & 0xFF;
    final b2 = c2 & 0xFF;

    final rmean = (r1 + r2) >> 1;
    final r = r1 - r2;
    final g = g1 - g2;
    final b = b1 - b2;

    return sqrt((((512 + rmean) * r * r) >> 8) + 4 * g * g + (((767 - rmean) * b * b) >> 8));
  }
}

// Input payload used by the background isolate.
class _ExtractionConfig {
  final Uint8List imageBytes;
  final int maxColors;
  _ExtractionConfig(this.imageBytes, this.maxColors);
}
